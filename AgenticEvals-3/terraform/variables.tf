variable "region" {
  description = "AWS region. Every lab's default REGION/AWS_REGION env var (bedrock-agentcore client, X-Ray exporter) is us-west-2 — keep this in sync if you change it."
  type        = string
  default     = "us-west-2"
}

variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
  default     = "genai-agents-workshop"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes <major>.<minor> version."
  type        = string
  default     = "1.31"
}

variable "vpc_cidr" {
  description = "CIDR block for the workshop VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone_count" {
  description = "Number of AZs to spread public/private subnets across."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all private subnets instead of one per AZ. Cheaper for a workshop; set false for production HA."
  type        = bool
  default     = true
}

variable "general_node_instance_types" {
  description = "Instance types for the general-purpose node group (UI, LiteLLM proxy, Milvus, Neo4j, Langfuse, agent pods)."
  type        = list(string)
  default     = ["m5.xlarge"]
}

variable "general_node_min_size" {
  type    = number
  default = 1
}

variable "general_node_max_size" {
  type    = number
  default = 4
}

variable "general_node_desired_size" {
  type    = number
  default = 2
}

variable "enable_neuron_node_group" {
  description = "Create the Inferentia2 node group for the self-managed track's vLLM model server. Leave false until you reach module 20-self-managed/200-strands-agents to avoid paying for an idle inf2 instance."
  type        = bool
  default     = false
}

variable "neuron_instance_types" {
  description = "Instance types for the Neuron (Inferentia2) node group that serves qwen2-5-3b-neuron via vLLM."
  type        = list(string)
  default     = ["inf2.xlarge"]
}

variable "neuron_node_min_size" {
  type    = number
  default = 0
}

variable "neuron_node_max_size" {
  type    = number
  default = 2
}

variable "neuron_node_desired_size" {
  type    = number
  default = 1
}

variable "tags" {
  description = "Tags applied to every resource this config creates."
  type        = map(string)
  default = {
    Project   = "genai-agents-workshop"
    ManagedBy = "terraform"
  }
}
