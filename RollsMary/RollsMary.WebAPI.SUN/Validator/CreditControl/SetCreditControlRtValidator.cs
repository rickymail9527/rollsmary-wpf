using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class SetCreditControlRtValidator : AbstractValidator<SetCreditControlRt> {
        public SetCreditControlRtValidator() {
            RuleFor(r => r.UpdBy).GreaterThan(0);
            RuleFor(r => r).NotEmpty();
            RuleFor(r => r.CreditControlList).NotEmpty();
        }
    }
}