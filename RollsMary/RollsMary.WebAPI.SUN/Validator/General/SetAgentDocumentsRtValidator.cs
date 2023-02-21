using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class SetAgentDocumentsRtValidator : AbstractValidator<SetAgentDocumentsRt> {
        public SetAgentDocumentsRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.AgentRowID).NotEmpty();
            RuleFor(r => r).SetValidator(new SetDocumentsRtValidator(pOptionListService));
        }
    }
}