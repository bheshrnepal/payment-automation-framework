// Jenkins CI/CD pipeline: runs the Robot regression on every commit and publishes the report.
pipeline {
    agent any

    parameters {
        choice(name: 'ENV', choices: ['qa', 'uat', 'local'], description: 'Target environment')
        string(name: 'TAGS', defaultValue: 'regression', description: 'Robot tags to include')
    }

    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Install') {
            steps { sh 'pip install -r requirements.txt' }
        }
        stage('Run Robot Tests in Parallel') {
            steps {
                sh """
                  pabot --processes 4 --outputdir results \
                        --variable ENV:${params.ENV} \
                        --include ${params.TAGS} tests/
                """
            }
        }
    }

    post {
        always {
            // Robot Framework Jenkins plugin: pass/fail trends + links to log.html / report.html
            robot outputPath: 'results', passThreshold: 100.0, unstableThreshold: 90.0
        }
        failure {
            echo 'Regression failed - defects to be logged in JIRA.'
        }
    }
}
