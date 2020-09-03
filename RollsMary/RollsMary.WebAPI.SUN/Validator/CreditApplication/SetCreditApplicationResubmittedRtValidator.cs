using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationResubmittedRtValidator : AbstractValidator<SetCreditApplicationResubmittedRt> {
        public SetCreditApplicationResubmittedRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.RowID).NotNull().GreaterThan(0);
            RuleFor(r => r.AppliedAmt).NotNull().GreaterThan(0);
            RuleFor(r => r.AppliedReason).NotEmpty();
            RuleFor(r => r.ResubmittedBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid ResubmittedBy id.");
        }
    }
}