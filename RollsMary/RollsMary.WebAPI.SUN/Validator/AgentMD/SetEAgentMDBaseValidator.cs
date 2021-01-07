using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDBaseValidator : AbstractValidator<SetEAgentMDBase> {
        public SetEAgentMDBaseValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty().WithMessage("Please input a valid agentCodeIn.");
            RuleFor(r => r.UpdBy).GreaterThan(0).WithMessage("Please input a valid updBy.");
        }
    }
}