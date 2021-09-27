using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice {
    public class GetNonStandardLossNoticeListByStatusRtValidator : AbstractValidator<GetNonStandardLossNoticeListByStatusRt> {
        private IOptionListService _optionListService;
        public GetNonStandardLossNoticeListByStatusRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.UsrRID).GreaterThan(0).WithMessage("Please input a valid user rid.");
            RuleFor(r => r.RecTypeKeys).Must(CheckRecTypeKeysValid).WithMessage("There are some rec type keys being not supported.");
            RuleFor(r => r.RecStatusKeys).Must(CheckRecStatusKeysValid).WithMessage("There are some rec status keys being not supported.");
            RuleFor(r => r.Page).GreaterThan(0).WithMessage("Please input a valid page.");
            RuleFor(r => r.PageSize).GreaterThan(0).WithMessage("Please input a valid page size.");
        }

        private bool CheckRecTypeKeysValid(List<string> pRecTypeKeys) {
            if (pRecTypeKeys == null)
                return true;
            else {
                var recTypeOptList = _optionListService.GetOptionListBy<string>(OptionListKey.NSLN_REC_TYPE);
                return !pRecTypeKeys.Any(pRecTypeKey => !recTypeOptList.Any(opt => opt.Key.Equals(pRecTypeKey)));
            }
        }

        private bool CheckRecStatusKeysValid(List<char> pRecStatusKeys) {
            return pRecStatusKeys == null || !pRecStatusKeys.Any(pRecStatusKey => !Share.Global.Constants.NonStandardLossNotice.VALID_STATUS_LIST.Any(status => status == pRecStatusKey));
        }
    }
}