# Lab 7: Monitoring and alerting

This lab observes the application and AKS cluster through Application Insights, availability monitoring, Log Analytics, and Container Insights.

## Application Insights

The .NET application sends telemetry through APPLICATIONINSIGHTS_CONNECTION_STRING. OTEL_SERVICE_NAME identifies the component as **devopsjourney-app** in Application Map.

Useful views include Live Metrics, Failures, Transaction Search, Application Map, and Logs.

This Application Insights resource uses classic table names in its portal query scope:

~~~kusto
requests
| where timestamp > ago(30m)
| extend DurationMs = duration / 1ms
| summarize
    Requests = count(),
    Failed = countif(success == false),
    AverageDurationMs = round(avg(DurationMs), 2),
    P95DurationMs = round(percentile(DurationMs, 95), 2)
  by name, resultCode
| order by Requests desc
~~~

Readiness, liveness, and availability probes can make request counts higher than manual visits.

## Availability monitoring

A Standard availability test named **devopsjourney-availability** monitors the public endpoint with one European location, a long interval, expected HTTP 200, and severity 2 email alerting through **devopsjourney-alerts**.

The test and action group were created in the portal and are not currently managed by Terraform. Delete them during teardown.

## Container Insights

Terraform enables the Azure Monitor Agent and creates:

- DCR MSCI-germanywestcentral-devopsjourney02e53b
- Association ContainerInsightsExtension
- Destination devopsjourney02e53b-law

The DCR uses ContainerLogV2, a five-minute interval, and namespace exclusions for cost control.

Verify the agent:

~~~bash
kubectl get pods \
  --namespace kube-system \
  | grep -E "ama-logs|omsagent"
~~~

Verify data:

~~~bash
WORKSPACE_ID="$(az monitor log-analytics workspace show \
  --resource-group DevOps-Journey \
  --workspace-name devopsjourney02e53b-law \
  --query customerId \
  --output tsv)"

az monitor log-analytics query \
  --workspace "$WORKSPACE_ID" \
  --analytics-query "
    union isfuzzy=true withsource=SourceTable
      KubePodInventory,
      ContainerLogV2,
      Heartbeat
    | where TimeGenerated > ago(1h)
    | summarize Records=count(), Latest=max(TimeGenerated) by SourceTable
    | order by SourceTable asc
  " \
  --output table
~~~

Heartbeat confirms the agent connection. KubePodInventory confirms inventory collection. ContainerLogV2 appears when matching containers write stdout or stderr.

## Portal navigation

The reliable current route is:

1. Open **Azure Monitor**.
2. Under **Insights**, select **Containers**.
3. Open **Monitored clusters**.
4. Select **devopsjourney02e53b**.

Depending on the portal layout, the AKS resource may alternatively show **Monitoring > Insights** or **Monitor**.

## Cost and completion

- Log Analytics retention: 30 days
- Daily ingestion cap: 0.1 GB
- Container Insights interval: five minutes
- Common system namespaces excluded where supported

The lab is complete when application telemetry and Application Map work, the availability measurement and alert test succeed, ama-logs pods run, DCR and association exist, and Heartbeat plus Kubernetes inventory reach Log Analytics.
