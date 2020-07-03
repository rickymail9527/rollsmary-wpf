using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class GetEAgentMDLstRtValidator : AbstractValidator<GetEAgentMDLstRt> {
        public GetEAgentMDLstRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}