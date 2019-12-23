using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetCreditApplicationCancelledRtValidator : AbstractValidator<SetCreditApplicationCancelledRt>
    {
        public SetCreditApplicationCancelledRtValidator()
        {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.UpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy id.");
        }
    }
}