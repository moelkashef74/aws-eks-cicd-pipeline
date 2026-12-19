pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    parameters {
        booleanParam(
            name: 'BUILD_ALL',
            defaultValue: false,
            description: 'Build and deploy all service images from main'
        )
    }

    environment {
        REPO            = '654654522276.dkr.ecr.us-east-1.amazonaws.com'
        ROADMAP_APP     = 'devops/roadmap'
        AUTH_APP        = 'devops/auth'
        FRONTEND_APP    = 'devops/frontend'
        TAG             = "v.${BUILD_NUMBER}"
        ROADMAP_FILE    = 'k8s-app/manifests/roadmap-deploy.yaml'
        AUTH_FILE       = 'k8s-app/manifests/auth-deploy.yaml'
        FRONTEND_FILE   = 'k8s-app/manifests/frontend-deploy.yaml'
        REGION          = 'us-east-1'
        CLUSTER_NAME    = 'my-eks-cluster'
    }

    stages {
        stage('Authenticate ECR & EKS') {
            steps {
                sh '''
                    set -eu
                    aws ecr get-login-password --region "${REGION}" | docker login --username AWS --password-stdin "${REPO}"
                    aws eks update-kubeconfig --region "${REGION}" --name "${CLUSTER_NAME}"
                '''
            }
        }

        stage('Build & Deploy Frontend') {
            when {
                anyOf {
                    changeset 'k8s-app/frontend/**'
                    expression { params.BUILD_ALL }
                }
            }
            steps {
                sh '''
                    set -eu
                    IMAGE="${REPO}/${FRONTEND_APP}:${TAG}"
                    docker build -t "${IMAGE}" k8s-app/frontend/
                    docker push "${IMAGE}"
                    sed -i "s|image: .*|image: ${IMAGE}|" "${FRONTEND_FILE}"
                    kubectl apply -f "${FRONTEND_FILE}"
                '''
            }
        }

        stage('Build & Deploy Auth') {
            when {
                anyOf {
                    changeset 'k8s-app/auth-service/**'
                    expression { params.BUILD_ALL }
                }
            }
            steps {
                sh '''
                    set -eu
                    IMAGE="${REPO}/${AUTH_APP}:${TAG}"
                    docker build -t "${IMAGE}" k8s-app/auth-service/
                    docker push "${IMAGE}"
                    sed -i "s|image: .*|image: ${IMAGE}|" "${AUTH_FILE}"
                    kubectl apply -f "${AUTH_FILE}"
                '''
            }
        }

        stage('Build & Deploy Roadmap') {
            when {
                anyOf {
                    changeset 'k8s-app/roadmap-service/**'
                    expression { params.BUILD_ALL }
                }
            }
            steps {
                sh '''
                    set -eu
                    IMAGE="${REPO}/${ROADMAP_APP}:${TAG}"
                    docker build -t "${IMAGE}" k8s-app/roadmap-service/
                    docker push "${IMAGE}"
                    sed -i "s|image: .*|image: ${IMAGE}|" "${ROADMAP_FILE}"
                    kubectl apply -f "${ROADMAP_FILE}"
                '''
            }
        }
    }
    post {
        always {
            sh 'docker rmi $(docker images ls -q) || true'
            sh 'docker logout'
        }
        success {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed!'
        }
    }
}
