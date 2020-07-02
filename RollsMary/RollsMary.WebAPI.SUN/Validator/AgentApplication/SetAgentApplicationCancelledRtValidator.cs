using FluentValidation;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class SetAgentApplicationCancelledRtValidator : AbstractValidator<SetAgentApplicationCancelledRt> {
        public SetAgentApplicationCancelledRtValidator() {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.UpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy id.");
        }
    }
}