using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class GetAgentLatestCreditApplicationRtValidator : AbstractValidator<GetAgentLatestCreditApplicationRt> {
        public GetAgentLatestCreditApplicationRtValidator() {
            RuleFor(r => r.SubRecType).Must(CheckSubRecTypeValid).WithMessage(string.Format("The sub rec type must be:[{0}, {1}]", Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP.ToString(), Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP.ToString()));

        }

        private bool CheckSubRecTypeValid(Share.Global.Constants.AgentApplication.SubRecType pSubRecType) {
            return pSubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || pSubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP;
        }
    }
}