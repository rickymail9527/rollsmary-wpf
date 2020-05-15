using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDTelValidator : AbstractValidator<SetEAgentMDTel> {
        private List<OptionView> _countryList, _mdTelRecTypeList;
        public SetEAgentMDTelValidator(IOptionListService pOptionListService) {
            _countryList = pOptionListService.GetOptionListBy<string>(OptionListKey.COUNTRY);
            _mdTelRecTypeList = pOptionListService.GetOptionListBy<string>(OptionListKey.MD_TEL_RECTYPE);
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r.RefRID).NotEmpty().WithMessage("Please input a valid RefRID.");
            RuleFor(r => r.RecType).NotEmpty().Must(CheckRecTypeValid).WithMessage("The recType is not supported.");
            RuleFor(r => r.CountryCode).Must(CheckCountryCodeValid).WithMessage("The countryCode is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetEAgentMDTel r) {
            return r.RecordState == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckRecTypeValid(string pRecType) {
            return string.IsNullOrEmpty(pRecType) || _mdTelRecTypeList.Any(opt => opt.Key.Equals(pRecType));
        }

        private bool CheckCountryCodeValid(string pCountryCode) {
            return string.IsNullOrEmpty(pCountryCode) || _countryList.Any(opt => opt.Key.Equals(pCountryCode));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}