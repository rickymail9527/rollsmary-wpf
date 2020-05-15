using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class SetCreditControlAssetValidator : AbstractValidator<SetCreditControlAsset> {
        private List<OptionView> _compNoList, _assetTypeList, _currCodeList;
        public SetCreditControlAssetValidator(IOptionListService pOptionListService) {
            _compNoList = pOptionListService.GetOptionListBy<string>(OptionListKey.COMPANY);
            _assetTypeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CREDIT_ASSET_TYPE);
            _currCodeList = pOptionListService.GetOptionListBy<string>(OptionListKey.CURRCODE);
            RuleFor(r => r).Must(CheckUpdatedRecordRowID).WithMessage("Please input a valid row id for UPDATE/DELETE.");
            RuleFor(r => r.CompNo).GreaterThan(0).Must(CheckCompNoValid).WithMessage("The compNo is not supported.");
            RuleFor(r => r.CageCodeIn).NotEmpty();
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.AssetType).Must(CheckAssetTypeValid).WithMessage("The assetType is not supported.");
            RuleFor(r => r.CurrCode).Must(CheckCurrCodeValid).WithMessage("The currCode is not supported.");
            RuleFor(r => r.EstimateAmt).GreaterThan(0);
            RuleFor(r => r.DocumentRID).GreaterThan(0);
            RuleFor(r => r.RecStatus).Must(CheckRecStatusValid).WithMessage("The recStatus is not supported.");
            RuleFor(r => r).Must(CheckUpdatedRecordRecStatus).WithMessage("Deleted records cannot be updated.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusValid).WithMessage("Please input a valid recordState.");
        }

        private bool CheckCompNoValid(int pCompNo) {
            if (pCompNo <= 0)
                return true;
            else {
                string sCompNo = pCompNo.ToString();
                return _compNoList.Any(opt => opt.Key.Equals(sCompNo));
            }
        }


        private bool CheckUpdatedRecordRowID(SetCreditControlAsset r) {
            if ((r.RecordState == RecordStatus.UPDATE || r.RecordState == RecordStatus.DELETE) && r.RowID <= 0) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckAssetTypeValid(string pAssetType) {

            return _assetTypeList.Any(opt => opt.Key.Equals(pAssetType));
        }

        private bool CheckCurrCodeValid(string pCurrCode) {

            return _currCodeList.Any(opt => opt.Key.Equals(pCurrCode));
        }

        private bool CheckRecStatusValid(char pRecStatus) {
            return CreditControlAsset.VALID_STATUS_LIST.Any(opt => (char)opt == pRecStatus);
        }

        private bool CheckUpdatedRecordRecStatus(SetCreditControlAsset r) {
            if (r.RecordState == RecordStatus.UPDATE && r.RecStatus == (char)CreditControlAssetStatus.TERMINATED) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckRecordStatusValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}