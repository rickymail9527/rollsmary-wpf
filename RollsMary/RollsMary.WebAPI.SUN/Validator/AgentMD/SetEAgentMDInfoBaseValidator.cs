using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDInfoBaseValidator : AbstractValidator<SetEAgentMDInfoBase> {
        public SetEAgentMDInfoBaseValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.UpdBy).GreaterThan(0).WithMessage("Please input a valid updBy.");
        }
    }
}