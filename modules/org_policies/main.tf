locals {
  target_org     = var.org_id != null ? var.org_id : null
  target_project = var.org_id == null && var.folder_id == null && var.project_id != null ? var.project_id : null
  target_folder  = var.org_id == null && var.folder_id != null ? var.folder_id : null
}

resource "google_organization_policy" "boolean_policies" {
  for_each = local.target_org != null ? var.boolean_policies : {}

  org_id     = local.target_org
  constraint = each.key

  boolean_policy {
    enforced = each.value.enforce
  }
}

resource "google_organization_policy" "list_policies" {
  for_each = local.target_org != null ? var.list_policies : {}

  org_id     = local.target_org
  constraint = each.key

  list_policy {
    inherit_from_parent = try(each.value.inherit_from_parent, false)
    suggested_value     = try(each.value.suggested_value, null)

    dynamic "allow" {
      for_each = try(each.value.allow, null) != null ? [each.value.allow] : []
      content {
        values = try(allow.value.values, null)
        all    = try(allow.value.all, null)
      }
    }

    dynamic "deny" {
      for_each = try(each.value.deny, null) != null ? [each.value.deny] : []
      content {
        values = try(deny.value.values, null)
        all    = try(deny.value.all, null)
      }
    }
  }
}

resource "google_project_organization_policy" "boolean_policies" {
  for_each = local.target_project != null ? var.boolean_policies : {}

  project    = local.target_project
  constraint = each.key

  boolean_policy {
    enforced = each.value.enforce
  }
}

resource "google_project_organization_policy" "list_policies" {
  for_each = local.target_project != null ? var.list_policies : {}

  project    = local.target_project
  constraint = each.key

  list_policy {
    inherit_from_parent = try(each.value.inherit_from_parent, false)
    suggested_value     = try(each.value.suggested_value, null)

    dynamic "allow" {
      for_each = try(each.value.allow, null) != null ? [each.value.allow] : []
      content {
        values = try(allow.value.values, null)
        all    = try(allow.value.all, null)
      }
    }

    dynamic "deny" {
      for_each = try(each.value.deny, null) != null ? [each.value.deny] : []
      content {
        values = try(deny.value.values, null)
        all    = try(deny.value.all, null)
      }
    }
  }
}

resource "google_folder_organization_policy" "boolean_policies" {
  for_each = local.target_folder != null ? var.boolean_policies : {}

  folder     = local.target_folder
  constraint = each.key

  boolean_policy {
    enforced = each.value.enforce
  }
}

resource "google_folder_organization_policy" "list_policies" {
  for_each = local.target_folder != null ? var.list_policies : {}

  folder     = local.target_folder
  constraint = each.key

  list_policy {
    inherit_from_parent = try(each.value.inherit_from_parent, false)
    suggested_value     = try(each.value.suggested_value, null)

    dynamic "allow" {
      for_each = try(each.value.allow, null) != null ? [each.value.allow] : []
      content {
        values = try(allow.value.values, null)
        all    = try(allow.value.all, null)
      }
    }

    dynamic "deny" {
      for_each = try(each.value.deny, null) != null ? [each.value.deny] : []
      content {
        values = try(deny.value.values, null)
        all    = try(deny.value.all, null)
      }
    }
  }
}

resource "google_access_context_manager_access_policy" "access_policy" {
  count  = var.create_access_context_manager_policy && local.target_org != null ? 1 : 0
  parent = "organizations/${local.target_org}"
  title  = var.access_context_manager_policy_title
}
