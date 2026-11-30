*** Settings ***
Documentation     Batch payment file validation using the custom Python library (PaymentUtils.py).
Resource          ../../resources/common.resource
Test Tags         batch


*** Variables ***
${OUTPUT_FOLDER}    ${OUTPUT DIR}${/}batch_files


*** Test Cases *** 
TC_BATCH_001 Valid ACH Batch File Passes Validation
    [Tags]    smoke    regression
    ${records}=    Generate Payment Records    count=30    payment_type=ACH
    Create Directory    ${OUTPUT_FOLDER}
    ${file}=       Create Batch File    ${OUTPUT_FOLDER}${/}ach_batch.txt    ${records}
    ${summary}=    Validate Batch File    ${file}
    Should Be Equal As Integers    ${summary}[record_count]    30

TC_BATCH_002 Valid SWIFT Batch File Passes Validation
    [Tags]    regression
    ${records}=    Generate Payment Records    count=10    payment_type=SWIFT
    Create Directory    ${OUTPUT_FOLDER}
    ${file}=       Create Batch File    ${OUTPUT_FOLDER}${/}swift_batch.txt    ${records}
    Validate Batch File    ${file}

TC_BATCH_003 Trailer Total Mismatch Is Detected
    [Documentation]    Negative test: the framework must catch a wrong trailer total.
    [Tags]    negative
    ${records}=    Generate Payment Records    count=5
    Create Directory    ${OUTPUT_FOLDER}
    ${file}=       Create Batch File    ${OUTPUT_FOLDER}${/}bad_total.txt    ${records}    corrupt_total=True
    Run Keyword And Expect Error    *Trailer total*    Validate Batch File    ${file}
