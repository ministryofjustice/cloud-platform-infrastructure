resource "opensearch_index_template" "live_kubernetes_cluster" {
  provider = opensearch.app_logs
  name     = "live_kubernetes_cluster"
  body     = <<EOF
{
  "index_patterns": [
    "live_kubernetes_cluster-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "15",
        "number_of_replicas": "1"
      }
    },
    "mappings": {
      "properties": {
        "time" : {
          "type" :  "date"
        }
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "live_kubernetes_ingress" {
  provider = opensearch.app_logs
  name     = "live_kubernetes_ingress"
  body     = <<EOF
{
  "index_patterns": [
    "live_kubernetes_ingress-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "20",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "live_eventrouter" {
  provider = opensearch.app_logs

  name = "live_eventrouter"
  body = <<EOF
{
  "index_patterns": [
    "live_eventrouter-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "live_ipamd" {
  provider = opensearch.app_logs
  name     = "live_ipamd"
  body     = <<EOF
{
  "index_patterns": [
    "live_ipamd-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "live_aws_routed_eni" {
  provider = opensearch.app_logs
  name     = "live_aws_routed_eni"
  body     = <<EOF
{
  "index_patterns": [
    "live_aws_routed_eni-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}


resource "opensearch_index_template" "manager_kubernetes_cluster" {
  provider = opensearch.app_logs

  name = "manager_kubernetes_cluster"
  body = <<EOF
{
  "index_patterns": [
    "manager_kubernetes_cluster-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "manager_kubernetes_ingress" {
  provider = opensearch.app_logs
  name     = "manager_kubernetes_ingress"
  body     = <<EOF
{
  "index_patterns": [
    "manager_kubernetes_ingress-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "manager_eventrouter" {
  provider = opensearch.app_logs
  name     = "manager_eventrouter"
  body     = <<EOF
{
  "index_patterns": [
    "manager_eventrouter-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "manager_ipamd" {
  provider = opensearch.app_logs
  name     = "manager_ipamd"
  body     = <<EOF
{
  "index_patterns": [
    "manager_ipamd-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}

resource "opensearch_index_template" "manager_aws_routed_eni" {
  provider = opensearch.app_logs
  name     = "manager_aws_routed_eni"
  body     = <<EOF
{
  "index_patterns": [
    "manager_aws_routed_eni-*"
  ],
  "template": {
    "settings": {
      "index": {
        "number_of_shards": "1",
        "number_of_replicas": "1"
      }
    }
  }
}
EOF
}
