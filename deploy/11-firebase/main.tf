module "firebase" {
  source = "../../modules/firebase"

  project_id                       = var.project_id
  location                         = var.region
  create_default_android_app       = var.create_default_android_app
  default_android_app_package_name = var.default_android_app_package_name
  default_android_app_display_name = var.default_android_app_display_name
  create_default_apple_app         = var.create_default_apple_app
  default_apple_app_bundle_id      = var.default_apple_app_bundle_id
  default_apple_app_display_name   = var.default_apple_app_display_name
  enable_test_lab                  = var.enable_test_lab
  enable_crashlytics               = var.enable_crashlytics
  enable_analytics                 = var.enable_analytics
  enable_performance               = var.enable_performance
  enable_fcm                       = var.enable_fcm
  enable_app_check                 = var.enable_app_check
  enable_remote_config             = var.enable_remote_config
  enable_app_check_play_integrity  = var.enable_app_check_play_integrity
  enable_app_check_app_attest      = var.enable_app_check_app_attest
  app_check_enforcement_services   = var.app_check_enforcement_services
  enable_firestore_rules           = var.enable_firestore_rules
  firestore_database_name          = var.firestore_database_name
}
