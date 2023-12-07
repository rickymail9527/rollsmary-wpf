using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgent;

namespace RollsMary.WebAPI.SUN.Validator.Agent {
    public class SetAgentOtherContactsListRtValidator : AbstractValidator<SetAgentOtherContactsListRt> {
        public SetAgentOtherContactsListRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty().WithMessage("Please input a valid agentCodeIn.");
            RuleFor(r => r.UpdBy).GreaterThan(0).WithMessage("Please input a valid updBy.");
        }
    }
}