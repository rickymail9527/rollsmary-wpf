using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDOtherInfoValidator : AbstractValidator<SetEAgentMDOtherInfo> {
        private List<OptionView> _otherComp, _currCode, _gamblingType;
        private readonly int FROM_YEAR, TO_YEAR;

        public SetEAgentMDOtherInfoValidator(IOptionListService pOptionListService) {
            var currentYear = DateTime.Now.Year;
            FROM_YEAR = currentYear - 3;
            TO_YEAR = currentYear + 3;
            _otherComp = pOptionListService.GetOptionListBy<string>(OptionListKey.MDCOMP);
            _currCode = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            _gamblingType = pOptionListService.GetOptionListBy<string>(OptionListKey.MD_GAMBLING_TYPE);
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r).Must(CheckFromDate).WithMessage($"The from month must be between 1 and 12 and from year must be between {FROM_YEAR} and {TO_YEAR}.");
            RuleFor(r => r).Must(CheckToDate).WithMessage($"The to month must be between 1 and 12 and to year must be between {FROM_YEAR} and {TO_YEAR}.");
            RuleFor(r => r).Must(CheckFromToDate).WithMessage($"The effective date cannot be greater than the expiry date.");
            RuleFor(r => r.OtherComp).Must(CheckMDCompValid).WithMessage("The other comp is not supported.");
            RuleFor(r => r).Must(ChecOtherCasinoNotInputForIncludedMDComps).WithMessage("The other casino can only by inputted for \"OTHER\" in the other comp.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r.CurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r.GamblingType).Must(CheckGamblingTypeValid).WithMessage("The gambling type is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetEAgentMDOtherInfo r) {
            return r.RecordState == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckFromDate(SetEAgentMDOtherInfo r) {
            return r.FromMonth > 0 && r.FromMonth < 13 && r.FromYear >= FROM_YEAR && r.FromYear <= TO_YEAR;
        }

        private bool CheckToDate(SetEAgentMDOtherInfo r) {
            return r.ToMonth > 0 && r.ToMonth < 13 && r.ToYear >= FROM_YEAR && r.ToYear <= TO_YEAR;
        }

        private bool CheckFromToDate(SetEAgentMDOtherInfo r) {
            if (r.ToYear > r.FromYear)
                return true;
            else if (r.FromYear == r.ToYear && r.ToMonth >= r.FromMonth)
                return true;
            else
                return false;
        }

        private bool CheckMDCompValid(string pOtherComp) {
            return string.IsNullOrEmpty(pOtherComp) || _otherComp.Any(opt => opt.Key.Equals(pOtherComp));
        }

        private bool ChecOtherCasinoNotInputForIncludedMDComps(SetEAgentMDOtherInfo r) {
            if ((r.OtherComp == null || string.Compare(r.OtherComp, ConstantString.OTHER_COMP_OTHERS, true) != 0) && !string.IsNullOrEmpty(r.OtherCasino))
                return false;
            else
                return true;
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return _currCode.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }

        private bool CheckGamblingTypeValid(string pGamblingType) {

            return string.IsNullOrEmpty(pGamblingType) || _gamblingType.Any(opt => opt.Key.Equals(pGamblingType));
        }
    }
}