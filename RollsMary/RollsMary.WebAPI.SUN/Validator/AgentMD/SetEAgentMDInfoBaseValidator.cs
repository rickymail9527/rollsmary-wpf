using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetEAgentMDInfoBaseValidator : AbstractValidator<SetEAgentMDInfoBase>
    {
        public SetEAgentMDInfoBaseValidator()
        {
            RuleFor(r => r.wRefRID).GreaterThan(0).WithMessage("Please input a valid refRID.");
            RuleFor(r => r.wAgentCodeIn).NotEmpty();
            RuleFor(r => r.wUpdBy).GreaterThan(0).WithMessage("Please input a valid updBy.");
        }
    }
}