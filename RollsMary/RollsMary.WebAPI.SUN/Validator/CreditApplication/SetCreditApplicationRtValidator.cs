using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication {
    public class SetCreditApplicationRtValidator : AbstractValidator<SetCreditApplicationRt> {
        private IOptionListService _optionListService;
        public SetCreditApplicationRtValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.RowID).NotEmpty().GreaterThan(0).WithMessage("Please input a valid row id.");
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("Please input a valid rec status.");
            RuleFor(r => r.AppliedAmt).NotNull().GreaterThan(0);
            RuleFor(r => r.AppliedReason).Must(CheckStringValueValid).WithMessage("Please input the applied reason.");
            RuleFor(r => r).NotEmpty().Must(CheckExaminedReasonValid).WithMessage("The examined reason can only be inputted when the status is APPROVED/REJECTED. For the status being REJECTED, please input the examined reason.");
            RuleFor(r => r.EffectiveDate).NotEmpty();
            RuleFor(r => r).Must(CheckCreditExpiryDate).WithMessage("For long term credit type, please do not input the credit expiry date. For the others, please input the credit expiry date.");
            RuleFor(r => r.CreditType).NotEmpty().Must(CheckCreditTypeValid).WithMessage("The credit type is not supported.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r).Must(CheckEffectiveDateNotGreaterThanExpiryDate).WithMessage("Effective Date cannot be greater than Expiry Date.");
            RuleFor(r => r.UpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy id.");
        }

        private bool CheckStringValueValid(string pValue)
        {
            return !string.IsNullOrWhiteSpace(pValue);
        }

        private bool CheckRecStatusValid(CreditApplicationStatus? pRecStatus)
        {
            return pRecStatus != null && Share.Global.Constants.CreditApplication.VALID_STATUS_LIST.Any(rs => pRecStatus == rs);
        }

        private bool CheckExaminedReasonValid(SetCreditApplicationRt r)
        {
            var hasExaminedReason = !string.IsNullOrWhiteSpace(r.ExaminedReason);
            if(hasExaminedReason)
            {
                if(r.RecStatus != CreditApplicationStatus.APPROVED && r.RecStatus != CreditApplicationStatus.REJECTED)
                return false;
            } else if(r.RecStatus == CreditApplicationStatus.REJECTED)
            {
                return false;
            }
            return true;
        }

        private bool CheckCreditExpiryDate(SetCreditApplicationRt r) {
            return (r.CreditType == CreditApplicationCreditType.LONG_TERM && r.CreditExpiryDate == null) || (r.CreditType != CreditApplicationCreditType.LONG_TERM && r.CreditExpiryDate != null);
        }

        private bool CheckEffectiveDateNotGreaterThanExpiryDate(SetCreditApplicationRt r) {
            return r.CreditExpiryDate == null || r.EffectiveDate.CompareTo(r.CreditExpiryDate) <= 0;
        }

        private bool CheckCreditTypeValid(string pCreditType) {
            return _optionListService.GetOptionListBy<string>(OptionListKey.CREDITTYPE).Any(opt => opt.Key.Equals(pCreditType));
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return _optionListService.GetOptionListBy<string>(OptionListKey.CURRCODE).Any(opt => opt.Key.Equals(pCurrCode));
        }
    }
}