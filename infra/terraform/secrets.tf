# The two Kubernetes Secrets Rag Lab's Deployment reads (k8s/rag-lab.yaml), as GitHub Actions secrets: the deploy job
# turns each into a Kubernetes Secret before it applies k8s/. Every value is read or generated here with your sign-ins,
# never typed or kept in a file, and none is in this public repo.

# Identifiers, not credentials: which Supabase project and which user owns the documents.
locals {
  supabase_project_ref = "fvdqlacimngvepzjsjwj" # RAG_Books
  owner_id             = "0f676b12-f4f7-44ee-9174-5a51f821d734"
}

data "supabase_apikeys" "rag_books" {
  project_ref = local.supabase_project_ref
}

# The embeddings model's account, used but not owned here.
data "azurerm_cognitive_account" "openai" {
  name                = "recruiteros"
  resource_group_name = "recruiteros"
}

# Secret rag-lab-env, as an env file (the deploy job uses kubectl create secret --from-env-file).
resource "github_actions_secret" "rag_lab_env" {
  repository  = "rag-lab"
  secret_name = "RAG_LAB_ENV"
  plaintext_value = join("\n", [
    "SUPABASE_URL=https://${local.supabase_project_ref}.supabase.co",
    "SUPABASE_PUBLISHABLE_KEY=${data.supabase_apikeys.rag_books.publishable_key}",
    "SUPABASE_SECRET_KEY=${one([for k in data.supabase_apikeys.rag_books.secret_keys : k.api_key if k.name == "default"])}",
    "AZURE_OPENAI_ENDPOINT=${data.azurerm_cognitive_account.openai.endpoint}",
    "AZURE_OPENAI_API_KEY=${data.azurerm_cognitive_account.openai.primary_access_key}",
    "OWNER_ID=${local.owner_id}",
  ])
}

# Secret acr-pull: the registry token that can only read rag-lab (registry.tf).
resource "github_actions_secret" "acr_pull" {
  repository      = "rag-lab"
  secret_name     = "ACR_PULL_DOCKERCONFIGJSON"
  plaintext_value = local.home_cluster_pull_dockerconfigjson
}
