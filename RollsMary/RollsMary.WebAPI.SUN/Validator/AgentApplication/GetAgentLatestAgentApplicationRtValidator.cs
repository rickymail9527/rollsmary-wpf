using FluentValidation;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class GetAgentLatestAgentApplicationRtValidator : AbstractValidator<GetAgentLatestAgentApplicationRt> {
        public GetAgentLatestAgentApplicationRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty().WithMessage("Please input a valid row id.");
        }
    }
}