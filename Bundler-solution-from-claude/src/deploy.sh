#!/bin/bash

source "$(dirname "$0")/common/logging.sh"
source "$(dirname "$0")/common/validation.sh"
source "$(dirname "$0")/common/aws-utils.sh"

# Main deployment logic
deploy_application() {
    log_info "Starting deployment"
    validate_environment
    deploy_to_aws
    log_info "Deployment complete"
}

# Script entry point
main() {
    deploy_application "$@"
}

# Execute if called directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi