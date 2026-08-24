output "kubelet_object_id" {
  value = azurerm_kubernetes_cluster.k8s.kubelet_identity[0].object_id
}

output "id" {
  description = "Resource ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.k8s.id
}