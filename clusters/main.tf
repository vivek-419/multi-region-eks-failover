module "primary" {
  source = "../modules/region-cluster"

  providers = {
    aws = aws.primary
  }

  region_name               = "us-east-1"
  cluster_name              = "${var.project_name}-us-east-1"
  vpc_cidr                  = "10.10.0.0/16"
  k8s_version               = var.k8s_version
  gh_deploy_role_arn        = var.gh_deploy_role_arn
  app_pod_identity_role_arn = var.app_pod_identity_role_arn
}

module "secondary" {
  count  = var.enable_secondary ? 1 : 0
  source = "../modules/region-cluster"

  providers = {
    aws = aws.secondary
  }

  region_name               = "us-east-2"
  cluster_name              = "${var.project_name}-us-east-2"
  vpc_cidr                  = "10.20.0.0/16"
  k8s_version               = var.k8s_version
  gh_deploy_role_arn        = var.gh_deploy_role_arn
  app_pod_identity_role_arn = var.app_pod_identity_role_arn
}
