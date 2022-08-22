using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiAgent;

namespace RollsMary.WebAPI.SUN.Validator.Agent {
    public class GetAgentOtherContactsListRtValidator : AbstractValidator<GetAgentOtherContactsListRt> {
        public GetAgentOtherContactsListRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
        }
    }
}