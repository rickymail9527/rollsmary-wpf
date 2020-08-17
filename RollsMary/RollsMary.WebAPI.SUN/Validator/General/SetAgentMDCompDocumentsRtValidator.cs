using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class SetGeneralDocumentsRtValidator : AbstractValidator<SetGeneralDocumentsRt> {
        public SetGeneralDocumentsRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.RefRID).NotEmpty();
            RuleFor(r => r).SetValidator(new SetDocumentsRtValidator(pOptionListService));
        }
    }
}