using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.General {
    public class GetDocumentListRtValidator : AbstractValidator<GetDocumentListRt> {
        private IOptionListService _optionListService;
        public GetDocumentListRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r).Must(CheckTypeList).WithMessage("There are any invalid types.");
            RuleFor(r => r.Page).GreaterThan(0);
            RuleFor(r => r.PageSize).GreaterThan(0);
        }

        private bool CheckTypeList(GetDocumentListRt pRt) {
            if (pRt.DocType == null || pRt.TypeList == null || !pRt.TypeList.Any())
                return true;
            var optionList = _optionListService.GetOptionListBy<string>(pRt.DocType.Value);
            return pRt.TypeList.Distinct().All(r => optionList.Any(opt => opt.Key.Equals(r)));
        }
    }
}