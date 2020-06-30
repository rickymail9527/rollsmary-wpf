using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class GetCreditApplicationPreloadDataRtValidator : AbstractValidator<GetCreditApplicationPreloadDataRt> {
        private readonly List<OptionView> subTypeLongList, currCodeList;
        public GetCreditApplicationPreloadDataRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.CREDIT_APP_LONG_SUB_TYPE, OptionListKey.CURRCODE });
            subTypeLongList = optionListMap[OptionListKey.CREDIT_APP_LONG_SUB_TYPE];
            currCodeList = optionListMap[OptionListKey.CURRCODE];
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.SubRecType).Must(CheckSubRecTypeValid).WithMessage(string.Format("The sub rec type must be:[{0}, {1}]", Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP.ToString(), Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP.ToString()));
            RuleFor(r => r).Must(CheckSubTypeValid).WithMessage("For long term, please provide a valid sub type. For temp, please pass null/empty.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
        }

        private bool CheckSubRecTypeValid(Share.Global.Constants.AgentApplication.SubRecType pSubRecType) {
            return pSubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || pSubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP;
        }

        private bool CheckSubTypeValid(GetCreditApplicationPreloadDataRt pRt) {
            bool isEmpty = string.IsNullOrEmpty(pRt.SubType);
            if (pRt.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP) {
                if (isEmpty) {
                    return true;
                }
            } else {
                if (!isEmpty && subTypeLongList.Any(st => st.Key.Equals(pRt.SubType))) {
                    return true;
                }
            }
            return false;
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}