using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class GetGeneralDocumentListRtValidator : AbstractValidator<GetGeneralDocumentListRt> {
        public GetGeneralDocumentListRtValidator(IOptionListService pOptionListService) {
            RuleFor(r => r.RefRID).NotEmpty();
            RuleFor(r => r).SetValidator(new GetDocumentListRtValidator(pOptionListService));
        }
    }
}