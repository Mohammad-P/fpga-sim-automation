pipeline {
  agent any

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  environment { PYTHONUNBUFFERED = '1' }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Setup') {
      steps { sh 'make setup' }
    }

    stage('Lint') {
      steps { sh 'make lint' }
    }

    stage('Unit Tests') {
      steps {
        sh 'mkdir -p reports && make test-junit'
      }
      post {
        always { junit 'reports/tests.xml' }
      }
    }

    stage('Build & Simulate') {
      steps { sh 'make sim' }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'reports/**', fingerprint: true
    }
    success { echo '✅ Pipeline finished successfully. Reports archived.' }
    failure { echo '❌ Pipeline failed. Check stage logs and test report.' }
  }
}
