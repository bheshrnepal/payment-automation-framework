"""
CUSTOM PYTHON KEYWORD LIBRARY
-----------------------------
Robot Framework turns every public method here into a keyword:
    generate_payment_records   ->  "Generate Payment Records"
    validate_batch_file        ->  "Validate Batch File"

Used for things that are easier in Python than in Robot syntax:
test data generation and batch payment file validation.

Batch file layout (pipe-delimited, like a simplified NACHA/bank file):
    H|<file_date YYYYMMDD>|<batch_id>
    D|<payment_id>|<type>|<amount>|<beneficiary>|<routing>|<swift>
    ...
    T|<record_count>|<total_amount>
"""
import csv
import random
import string
from datetime import date
from decimal import Decimal, InvalidOperation

from robot.api import logger
from robot.api.deco import keyword, library


@library(scope="GLOBAL")
class PaymentUtils:

    # ------------------------------------------------------------ test data
    @keyword
    def generate_routing_number(self):
        """Returns a random 9-digit routing number."""
        return "".join(random.choices(string.digits, k=9))

    @keyword
    def generate_swift_code(self):
        """Returns a random 8-character SWIFT/BIC code (e.g. ABCDUS33)."""
        bank = "".join(random.choices(string.ascii_uppercase, k=4))
        return f"{bank}US{random.randint(10, 99)}"

    @keyword
    def generate_payment_records(self, count=5, payment_type="ACH"):
        """Creates ``count`` valid payment records as a list of dictionaries."""
        records = []
        for i in range(int(count)):
            ptype = payment_type.upper()
            records.append({
                "payment_id": f"PMT{9000 + i}",
                "payment_type": ptype,
                "amount": f"{random.uniform(10, 9999):.2f}",
                "beneficiary": f"Vendor {random.choice(string.ascii_uppercase)}{i}",
                "routing_number": self.generate_routing_number() if ptype != "SWIFT" else "",
                "swift_code": self.generate_swift_code() if ptype == "SWIFT" else "",
            })
        logger.info(f"Generated {len(records)} {payment_type} records")
        return records

    @keyword
    def read_test_data(self, csv_path):
        """Reads a CSV test-data file and returns a list of dictionaries (one per row)."""
        with open(csv_path, newline="") as fh:
            rows = list(csv.DictReader(fh))
        logger.info(f"Loaded {len(rows)} rows from {csv_path}")
        return rows

    # ------------------------------------------------------------ batch files
    @keyword
    def create_batch_file(self, path, records, batch_id="BATCH001", corrupt_total=False):
        """Writes a batch payment file. ``corrupt_total=True`` makes a bad trailer (negative test)."""
        total = sum(Decimal(r["amount"]) for r in records)
        if str(corrupt_total).lower() == "true":
            total += Decimal("1.00")
        with open(path, "w", newline="") as fh:
            writer = csv.writer(fh, delimiter="|")
            writer.writerow(["H", date.today().strftime("%Y%m%d"), batch_id])
            for r in records:
                writer.writerow(["D", r["payment_id"], r["payment_type"], r["amount"],
                                 r["beneficiary"], r["routing_number"], r["swift_code"]])
            writer.writerow(["T", len(records), f"{total:.2f}"])
        return path

    @keyword
    def validate_batch_file(self, path):
        """Validates header, every detail row, and that the trailer count and total match.

        Fails the test with a clear list of every problem found.
        Returns a summary dictionary: record_count, total_amount.
        """
        with open(path, newline="") as fh:
            rows = [r for r in csv.reader(fh, delimiter="|") if r]

        errors = []
        if not rows or rows[0][0] != "H":
            errors.append("Missing header record (H)")
        if not rows or rows[-1][0] != "T":
            errors.append("Missing trailer record (T)")
        if errors:
            raise AssertionError("; ".join(errors))

        header, trailer, details = rows[0], rows[-1], rows[1:-1]
        if len(header[1]) != 8 or not header[1].isdigit():
            errors.append(f"Header date '{header[1]}' is not YYYYMMDD")

        total = Decimal("0")
        seen_ids = set()
        for line_no, row in enumerate(details, start=2):
            if row[0] != "D" or len(row) != 7:
                errors.append(f"Line {line_no}: bad detail record layout")
                continue
            _, pid, ptype, amount, beneficiary, routing, swift = row
            if pid in seen_ids:
                errors.append(f"Line {line_no}: duplicate payment id {pid}")
            seen_ids.add(pid)
            if ptype not in ("ACH", "WIRE", "SWIFT"):
                errors.append(f"Line {line_no}: invalid payment type {ptype}")
            try:
                amt = Decimal(amount)
                if amt <= 0:
                    errors.append(f"Line {line_no}: amount must be > 0")
                total += amt
            except InvalidOperation:
                errors.append(f"Line {line_no}: amount '{amount}' is not numeric")
            if not beneficiary.strip():
                errors.append(f"Line {line_no}: beneficiary is blank")
            if ptype in ("ACH", "WIRE") and not (len(routing) == 9 and routing.isdigit()):
                errors.append(f"Line {line_no}: routing number '{routing}' invalid")
            if ptype == "SWIFT" and len(swift) not in (8, 11):
                errors.append(f"Line {line_no}: SWIFT code '{swift}' invalid")

        if int(trailer[1]) != len(details):
            errors.append(f"Trailer count {trailer[1]} != actual records {len(details)}")
        if Decimal(trailer[2]) != total:
            errors.append(f"Trailer total {trailer[2]} != sum of amounts {total:.2f}")

        if errors:
            raise AssertionError("Batch file validation failed:\n  - " + "\n  - ".join(errors))

        logger.info(f"Batch file OK: {len(details)} records, total {total:.2f}")
        return {"record_count": len(details), "total_amount": f"{total:.2f}"}
