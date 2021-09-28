using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class GetCreditControlContactPastResponseRtValidator : AbstractValidator<GetCreditControlContactPastResponseRt> {
        public GetCreditControlContactPastResponseRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}