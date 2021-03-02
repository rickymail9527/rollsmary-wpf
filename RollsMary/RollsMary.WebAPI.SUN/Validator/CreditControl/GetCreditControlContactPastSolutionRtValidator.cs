using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class GetCreditControlContactPastSolutionRtValidator : AbstractValidator<GetCreditControlContactPastSolutionRt> {
        public GetCreditControlContactPastSolutionRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}