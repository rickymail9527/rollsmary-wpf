using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class GetCreditControlRtValidator : AbstractValidator<GetCreditControlRt> {
        public GetCreditControlRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}