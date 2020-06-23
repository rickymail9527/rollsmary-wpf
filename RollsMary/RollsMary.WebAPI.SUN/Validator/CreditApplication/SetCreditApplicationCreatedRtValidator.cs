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
            RuleFor(r => r.Dtl).NotEmpty();
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationCreatedDtlRtValidator(mainTypeLongList, subTypeLongList)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP);
            RuleForEach(r => r.Dtl).SetValidator(new SetCreditApplicationCreatedDtlRtValidator(mainTypeTempList, null)).When(r => r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP);
            RuleFor(r => r).Must(CheckCreditExpiryDate).WithMessage("For long term credit type, please do not input the credit expiry date. For the others, please input the credit expiry date.");
            RuleFor(r => r.AppliedAmt).NotNull().GreaterThan(0);
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r).SetValidator(new SetAgentApplicationCreatedRtValidator(pOptionListService));
        }

        private bool CheckSubRecTypeValid(Share.Global.Constants.AgentApplication.SubRecType pSubType) {
            return pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP || pSubType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_TEMP_APP;
        }

        private bool CheckCreditExpiryDate(SetCreditApplicationCreatedRt r) {
            bool isLongTerm = r.SubRecType == Share.Global.Constants.AgentApplication.SubRecType.CREDIT_LONG_APP;
            return (isLongTerm && r.CreditExpiryDate == null) || (!isLongTerm && r.CreditExpiryDate != null);
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}