pipeline {
  agent any
  environment { IMAGE = "production-devsecops-platform:${env.BUILD_NUMBER}" }
  stages {
    stage('Test') { steps { sh 'python3 -m unittest discover -s tests -v' } }
    stage('Secret scan') { steps { sh 'gitleaks detect --source . --config .gitleaks.toml || true' } }
    stage('SonarQube') { steps { sh 'sonar-scanner -Dsonar.projectKey=production-devsecops-platform || echo "configure SonarQube server/token"' } }
    stage('Build image') { steps { sh 'docker build -t $IMAGE .' } }
    stage('Trivy scan') { steps { sh 'trivy image --severity HIGH,CRITICAL --exit-code 1 $IMAGE' } }
    stage('OWASP Dependency-Check') { steps { sh 'dependency-check --scan . --format HTML || echo "configure OWASP plugin"' } }
    stage('Push to ECR') { when { branch 'main' } steps { sh 'echo "aws ecr get-login-password | docker login; docker push <account>.dkr.ecr.<region>.amazonaws.com/$IMAGE"' } }
    stage('Deploy (Helm/ArgoCD)') { when { branch 'main' } steps { sh 'echo "update helm values image tag + git commit -> Argo CD syncs; or helm upgrade --install"' } }
  }
  post { always { echo 'Pipeline finished. Configure Jenkins credentials for ECR/Sonar/kubeconfig; never commit secrets.' } }
}
