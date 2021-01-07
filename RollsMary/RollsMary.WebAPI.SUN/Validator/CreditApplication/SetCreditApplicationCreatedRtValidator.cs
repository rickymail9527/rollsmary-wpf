using FluentValidation;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationCreatedRtValidator : AbstractValidator<SetCreditApplicationCreatedRt> {
        private readonly List<OptionView> mainTypeLongList, mainTypeTempList, subTypeLongList, currCodeList;
        public SetCreditApplicationCreatedRtValidator(IOptionListService pOptionListService) {
            var optionListMap = pOptionListService.GetOptionListBy<string>(new List<OptionListKey> { OptionListKey.CREDIT_APP_LONG_MAIN_TYPE, OptionListKey.CREDIT_APP_TEMP_MAIN_TYPE, OptionListKey.CREDIT_APP_LONG_SUB_TYPE, OptionListKey.CURRCODE });
            mainTypeLongList = optionListMap[OptionListKey.CREDIT_APP_LONG_MAIN_TYPE];
            mainTypeTempList = optionListMap[OptionListKey.CREDIT_APP_TEMP_MAIN_TYPE];
            subTypeLongList = optionListMap[OptionListKey.CREDIT_APP_LONG_SUB_TYPE];
            currCodeList = optionListMap[OptionListKey.CURRCODE];
            RuleFor(r => r.SubRecType).Must(CheckSubRecTypeValid).WithMessage(string.Format("The sub rec type must be:[{0}, {1}]", Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP.ToString(), Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP.ToString()));
            RuleFor(r => r.CurrCode).Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationCreatedDtlRtValidator(mainTypeLongList, subTypeLongList)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP);
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationCreatedDtlRtValidator(mainTypeTempList, null)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP);
            RuleFor(r => r).Must(CheckCreditExpiryDate).WithMessage("For long term credit type, please do not input the credit expiry date. For the others, please input the credit expiry date.");
            RuleFor(r => r).NotEmpty().Must(CheckCreditExpiryDateRequired).WithMessage(string.Format("For only {0} mainType, please do not provide credit expiry date. Otherwise, please provide a valid credit expiry date.", string.Join(", ", Share.Global.Constants.CreditApplication.VALID_CREDIT_EXPIRY_DATE_SKIP_LIST)));
            RuleFor(r => r).NotEmpty().Must(CheckAppliedAmtRequired).WithMessage(string.Format("For only {0} mainType, please do not provide applied amount. Otherwise, please provide a positive applied amount.", string.Join(", ", Share.Global.Constants.CreditApplication.VALID_APPLIED_AMT_SKIP_LIST)));
            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
        }

        private bool CheckSubRecTypeValid(Share.Global.Constants.AgentApplication.SubRecType pSubType) {
            return pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP;
        }

        private bool CheckCreditExpiryDateRequired(SetCreditApplicationCreatedRt pRt) {
            if (pRt.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || !(pRt?.Dtl?.Any() ?? true))
                return true;
            else if (pRt.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP &&
                 pRt.Dtl.All(r => r.MainType != null && Share.Global.Constants.CreditApplication.VALID_CREDIT_EXPIRY_DATE_SKIP_LIST.Any(opt => opt.ToString().Equals(r.MainType)))) {
                return pRt.CreditExpiryDate == null;
            } else {
                return pRt.CreditExpiryDate != null;
            }
        }

        private bool CheckAppliedAmtRequired(SetCreditApplicationCreatedRt pRt) {
            if (!pRt?.Dtl?.Any() ?? true)
                return true;
            if (pRt.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP &&
                pRt.Dtl.Count() == 1 && pRt.Dtl.Any(r => r.MainType != null && Share.Global.Constants.CreditApplication.VALID_APPLIED_AMT_SKIP_LIST.Any(opt => opt.ToString().Equals(r.MainType)))) {
                return pRt.AppliedAmt == null;
            } else {
                return pRt.AppliedAmt != null && pRt.AppliedAmt > 0;
            }
        }

        private bool CheckCurrCodeValid(string pCurrCode) {
            return !string.IsNullOrEmpty(pCurrCode) && currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckCreditExpiryDate(SetCreditApplicationCreatedRt r) {
            bool isLongTerm = r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP;
            return (isLongTerm && r.CreditExpiryDate == null) || !isLongTerm;
        }
    }
}