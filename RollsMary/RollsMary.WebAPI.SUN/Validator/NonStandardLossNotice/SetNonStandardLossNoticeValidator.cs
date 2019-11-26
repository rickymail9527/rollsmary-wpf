using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice {
    public class SetNonStandardLossNoticeValidator : AbstractValidator<SetNonStandardLossNotice> {
        private IOptionListService _optionListService;
        public SetNonStandardLossNoticeValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            RuleFor(r => r.CompNo).GreaterThan(0).Must(CheckCompNoValid).WithMessage("The compNo is not supported.");
            RuleFor(r => r).Must(CheckUpdatedRecordRowID).WithMessage("Please input a valid row id for UPDATE/DELETE.");
            RuleFor(r => r).Must(CheckUpdatedAndDeletedRecordRecStatus).WithMessage("For UPDATE/DELETE, the rec status has to be P(Pending) or A(Submitted).");
            RuleFor(r => r).Must(CheckUpdatedRecordRecStatus).WithMessage("Deleted records cannot be updated.");
            RuleFor(r => r).Must(CheckDeletedRecordRecStatus).WithMessage("Only pending records can be deleted.");
            RuleFor(r => r).Must(CheckNewPendingRecord).WithMessage("At least one of agentCodeIn, rec type, rec date or reason has to be inputted.");
            RuleFor(r => r).Must(CheckSubmittedRecord).WithMessage("For isSubmitted being true or rec status being A(Submitted), agentCodeIn, rec type, rec date, title and reason have to be inputted.");
            RuleFor(r => r.RecType).Must(CheckRecTypeKeyValid).WithMessage("The rec type is not supported.");
            RuleFor(r => r).Must(CheckUpdatedAndDeletedRecordCrtBy).WithMessage("For UPDATE/DELETE, the crtBy has to be inputted with a valid user id.");
        }

        private bool CheckCompNoValid(int pCompNo) {
            if (pCompNo <= 0)
                return true;
            else {
                var companyOptList = _optionListService.GetOptionListBy<string>(OptionListKey.COMPANY);
                string sCompNo = pCompNo.ToString();
                return companyOptList.Any(opt => opt.Key.Equals(sCompNo));
            }
        }

        private bool CheckRecTypeKeyValid(string pRecTypeKey) {
            if (string.IsNullOrEmpty(pRecTypeKey))
                return true;
            else {
                var recTypeOptList = _optionListService.GetOptionListBy<string>(OptionListKey.NSLN_REC_TYPE);
                return recTypeOptList.Any(opt => opt.Key.Equals(pRecTypeKey));
            }
        }


        private bool CheckUpdatedRecordRowID(SetNonStandardLossNotice r) {
            if ((r.RecordStatus == RecordStatus.UPDATE || r.RecordStatus == RecordStatus.DELETE) && r.RowID <= 0) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckUpdatedAndDeletedRecordRecStatus(SetNonStandardLossNotice r) {
            if ((r.RecordStatus == RecordStatus.UPDATE || r.RecordStatus == RecordStatus.DELETE) && (r.RecStatus != Share.Global.Constants.NonStandardLossNotice.PENDING && r.RecStatus != Share.Global.Constants.NonStandardLossNotice.SUBMITTED)) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckUpdatedRecordRecStatus(SetNonStandardLossNotice r) {
            if (r.RecordStatus == RecordStatus.UPDATE && r.RecStatus == Share.Global.Constants.NonStandardLossNotice.DELETED) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckDeletedRecordRecStatus(SetNonStandardLossNotice r) {
            if (r.RecordStatus == RecordStatus.DELETE && r.RecStatus != Share.Global.Constants.NonStandardLossNotice.PENDING) {
                return false;
            } else {
                return true;
            }
        }

        private bool CheckNewPendingRecord(SetNonStandardLossNotice r) {
            if (r.RecordStatus == RecordStatus.INSERT) {
                if (!string.IsNullOrEmpty(r.AgentCodeIn) || !string.IsNullOrEmpty(r.RecType) || r.RecDate != null || !string.IsNullOrWhiteSpace(r.Reason)) {
                    return true;
                } else {
                    return false;
                }
            } else {
                return true;
            }
        }

        private bool CheckSubmittedRecord(SetNonStandardLossNotice r) {
            if (r.IsSubmitted || r.RecStatus == Share.Global.Constants.NonStandardLossNotice.SUBMITTED) {
                if (string.IsNullOrEmpty(r.AgentCodeIn) || string.IsNullOrEmpty(r.RecType) || r.RecDate == null || string.IsNullOrEmpty(r.Title) || string.IsNullOrWhiteSpace(r.Reason)) {
                    return false;
                } else {
                    return true;
                }
            } else {
                return true;
            }
        }

        private bool CheckUpdatedAndDeletedRecordCrtBy(SetNonStandardLossNotice r) {
            if ((r.RecordStatus == RecordStatus.UPDATE || r.RecordStatus == RecordStatus.DELETE) && r.CrtBy <= 0) {
                return false;
            } else {
                return true;
            }
        }
    }
}