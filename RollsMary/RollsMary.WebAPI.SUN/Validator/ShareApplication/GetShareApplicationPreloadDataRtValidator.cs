using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.ShareApplication {
    public class GetShareApplicationPreloadDataRtValidator : AbstractValidator<GetShareApplicationPreloadDataRt> {
        private readonly List<OptionView> currCodeList;
        public GetShareApplicationPreloadDataRtValidator(IOptionListService pOptionListService) {
            currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r.UserRID).GreaterThan(0);
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}