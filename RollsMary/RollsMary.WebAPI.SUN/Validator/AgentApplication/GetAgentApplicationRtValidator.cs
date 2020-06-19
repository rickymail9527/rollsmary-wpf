using FluentValidation;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class GetAgentApplicationRtValidator : AbstractValidator<GetAgentApplicationRt> {
        public GetAgentApplicationRtValidator() {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
        }
    }
}