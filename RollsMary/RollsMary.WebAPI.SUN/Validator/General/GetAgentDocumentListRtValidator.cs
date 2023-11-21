using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class GetAgentDocumentListRtValidator : AbstractValidator<GetAgentDocumentListRt> {
        public GetAgentDocumentListRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r).SetValidator(new GetDocumentListRtValidator(pOptionListService));
        }
    }
}