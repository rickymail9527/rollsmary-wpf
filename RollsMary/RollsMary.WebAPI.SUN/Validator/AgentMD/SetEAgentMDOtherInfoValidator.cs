using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetEAgentMDOtherInfoValidator : AbstractValidator<SetEAgentMDOtherInfo>
    {
        private List<OptionView> _otherComp, _currCode;
        private readonly int FROM_YEAR, TO_YEAR;

        public SetEAgentMDOtherInfoValidator(IOptionListService pOptionListService)
        {
            var currentYear = DateTime.Now.Year;
            FROM_YEAR = currentYear - 3;
            TO_YEAR = currentYear + 3;
            _otherComp = pOptionListService.GetOptionListBy<string>(OptionListKey.MDCOMP);
            _currCode = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r).Must(CheckFromDate).WithMessage($"The from month must be between 1 and 12 and from year must be between {FROM_YEAR} and {TO_YEAR}.");
            RuleFor(r => r).Must(CheckToDate).WithMessage($"The to month must be between 1 and 12 and to year must be between {FROM_YEAR} and {TO_YEAR}.");
            RuleFor(r => r).Must(CheckFromToDate).WithMessage($"The effective date cannot be greater than the expiry date.");
            RuleFor(r => r.wOtherComp).Must(CheckMDCompValid).WithMessage("The other comp is not supported.");
            RuleFor(r => r).Must(ChecOtherCasinoNotInputForIncludedMDComps).WithMessage("The other casino can only by inputted for \"OTHER\" in the other comp.");
            RuleFor(r => r.wCurrCode).NotEmpty().Must(CheckCurrCodeValid).WithMessage("The curr Code is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetEAgentMDOtherInfo r)
        {
            return r.RecordState == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckFromDate(SetEAgentMDOtherInfo r)
        {
            return r.wFromMonth > 0 && r.wFromMonth < 13 && r.wFromYear >= FROM_YEAR && r.wFromYear <= TO_YEAR;
        }

        private bool CheckToDate(SetEAgentMDOtherInfo r)
        {
            return r.wToMonth > 0 && r.wToMonth < 13 && r.wToYear >= FROM_YEAR && r.wToYear <= TO_YEAR;
        }

        private bool CheckFromToDate(SetEAgentMDOtherInfo r)
        {
            if (r.wToYear > r.wFromYear)
                return true;
            else if (r.wFromYear == r.wToYear && r.wToMonth >= r.wFromMonth)
                return true;
            else
                return false;
        }

        private bool CheckMDCompValid(string pOtherComp)
        {
            return string.IsNullOrEmpty(pOtherComp) || _otherComp.Any(opt => opt.Key.Equals(pOtherComp));
        }

        private bool ChecOtherCasinoNotInputForIncludedMDComps(SetEAgentMDOtherInfo r)
        {
            if ((r.wOtherComp == null || string.Compare(r.wOtherComp, ConstantString.OTHER_COMP_OTHERS, true) != 0) && !string.IsNullOrEmpty(r.wOtherCasino))
                return false;
            else
                return true;
        }

        private bool CheckCurrCodeValid(string pCurrCode)
        {

            return _currCode.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus)
        {
            return pRecordStatus != RecordStatus.UNKNOWN;
        }
    }
}