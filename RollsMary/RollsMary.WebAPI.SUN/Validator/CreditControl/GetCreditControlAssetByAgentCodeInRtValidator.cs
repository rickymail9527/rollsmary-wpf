using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class GetCreditControlAssetByAgentCodeInRtValidator : AbstractValidator<GetCreditControlAssetByAgentCodeInRt> {
        public GetCreditControlAssetByAgentCodeInRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.Page).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page.");
            RuleFor(r => r.PageSize).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page size.");
        }
    }
}