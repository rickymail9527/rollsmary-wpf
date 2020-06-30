using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.Agent {
    public class SetAgentOtherContactsValidator : AbstractValidator<SetAgentOtherContacts> {
        private List<OptionView> _countryList, _relationList;
        public SetAgentOtherContactsValidator(IOptionListService pOptionListService) {
            _countryList = pOptionListService.GetOptionListBy<string>(OptionListKey.COUNTRY);
            _relationList = pOptionListService.GetOptionListBy<string>(OptionListKey.AGENT_OTHER_CONTACT_RELATION);
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r.FullName).NotEmpty().WithMessage("Please input a valid fullName.");
            RuleFor(r => r.Tel).NotEmpty().WithMessage("Please input a valid tel.");
            RuleFor(r => r.CountryCode).NotEmpty().Must(CheckCountryCodeValid).WithMessage("The countryCode is not supported.");
            RuleFor(r => r.Relation).NotEmpty().Must(CheckRelationValid).WithMessage("The relation is not supported.");
            RuleFor(r => r.RecordStatus).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetAgentOtherContacts r) {
            return r.RecordStatus == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckCountryCodeValid(string pCountryCode) {
            return string.IsNullOrEmpty(pCountryCode) || _countryList.Any(opt => opt.Key.Equals(pCountryCode));
        }

        private bool CheckRelationValid(string pRelation) {
            return string.IsNullOrEmpty(pRelation) || _relationList.Any(opt => opt.Key.Equals(pRelation));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}