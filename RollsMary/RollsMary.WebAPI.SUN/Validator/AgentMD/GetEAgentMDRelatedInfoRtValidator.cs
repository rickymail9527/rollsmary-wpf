using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class GetEAgentMDRelatedInfoRtValidator : AbstractValidator<GetEAgentMDRelatedInfoRt>
    {
        public GetEAgentMDRelatedInfoRtValidator()
        {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.UserID).GreaterThan(0).WithMessage("Please input a valid userID.");
        }
    }
}