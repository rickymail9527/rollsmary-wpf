using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetEAgentMDInfoRtValidator : AbstractValidator<GetEAgentMDInfoRt>
    {
        public GetEAgentMDInfoRtValidator()
        {
            RuleFor(r => r.UserID).GreaterThan(0).WithMessage("Please input a valid userID.");
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.IsNew).Must(CheckIsNewValid).WithMessage("The IsNew can be only \"Y\" or \"N\".");
        }

        private bool CheckIsNewValid(IsNew pIsNew)
        {
            return pIsNew != IsNew.UNKNOWN;
        }
    }
}