using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationRtValidator : AbstractValidator<SetCreditApplicationRt> {
        private List<OptionView> mainTypeLongList, mainTypeTempList, subTypeLongList, currCodeList;
        public SetCreditApplicationRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.CREDIT_APP_LONG_MAIN_TYPE, OptionListKey.CREDIT_APP_TEMP_MAIN_TYPE, OptionListKey.CREDIT_APP_LONG_SUB_TYPE, OptionListKey.CURRCODE });
            mainTypeLongList = optionListMap[OptionListKey.CREDIT_APP_LONG_MAIN_TYPE];
            mainTypeTempList = optionListMap[OptionListKey.CREDIT_APP_TEMP_MAIN_TYPE];
            subTypeLongList = optionListMap[OptionListKey.CREDIT_APP_LONG_SUB_TYPE];
            currCodeList = optionListMap[OptionListKey.CURRCODE];
            RuleFor(r => r).SetValidator(new SetAgentApplicationRtValidator(pOptionListService));
            RuleFor(r => r.SubRecType).Must(CheckSubRecTypeValid).WithMessage(string.Format("The sub rec type must be:[{0}, {1}]", Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP.ToString(), Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP.ToString()));
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationDtlRtValidator(mainTypeLongList, subTypeLongList)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP);
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationDtlRtValidator(mainTypeTempList, null)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP);
            RuleFor(r => r).Must(CheckCreditExpiryDate).WithMessage("For long term credit type, please do not input the credit expiry date. For the others, please input the credit expiry date.");
            RuleFor(r => r.AppliedAmt).Must(CheckAppliedAmtValid).WithMessage("The appliedAmt can only be null for not update or a number greater than 0.");
            RuleFor(r => r.CurrCode).Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
        }

        private bool CheckSubRecTypeValid(Share.Global.Constants.AgentApplication.SubRecType pSubType) {
            return pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP;
        }

        private bool CheckAppliedAmtValid(decimal? pAppliedAmt) {
            return pAppliedAmt == null || pAppliedAmt > 0;
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return pCurrCode == null || currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckCreditExpiryDate(SetCreditApplicationRt r) {
            bool isLongTerm = r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP;
            return (isLongTerm && r.CreditExpiryDate == null) || (!isLongTerm && r.CreditExpiryDate != null);
        }
    }
}