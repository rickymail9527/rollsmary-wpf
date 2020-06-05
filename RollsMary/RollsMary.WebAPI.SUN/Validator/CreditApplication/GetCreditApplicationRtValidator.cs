using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetCreditApplicationRtValidator : AbstractValidator<GetCreditApplicationRt>
    {
        public GetCreditApplicationRtValidator()
        {
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.UserID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid user id.");
        }
    }
}