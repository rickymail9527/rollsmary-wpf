using FluentValidation;
using RollsMary.WebAPI.SUN.Models.AgentApplication;

namespace RollsMary.WebAPI.SUN.Validator.AgentApplication {
    public class GetReturnedCommissionAndPenaltyApplicationPreloadDataRtValidator : AbstractValidator<GetReturnedCommissionAndPenaltyApplicationPreloadDataRt> {
        public GetReturnedCommissionAndPenaltyApplicationPreloadDataRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}