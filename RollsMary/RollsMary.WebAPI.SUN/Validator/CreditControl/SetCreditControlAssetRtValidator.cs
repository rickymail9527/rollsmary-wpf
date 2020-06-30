using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class SetCreditControlAssetRtValidator : AbstractValidator<SetCreditControlAssetRt> {
        public SetCreditControlAssetRtValidator() {
            RuleFor(r => r.UpdBy).GreaterThan(0);
            RuleFor(r => r).NotEmpty();
            RuleFor(r => r.CreditControlAssetList).NotEmpty();
        }
    }
}