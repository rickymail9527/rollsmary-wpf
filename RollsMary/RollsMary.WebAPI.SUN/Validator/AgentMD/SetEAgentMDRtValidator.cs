using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDRtValidator : AbstractValidator<SetEAgentMDRt> {
        public SetEAgentMDRtValidator() {
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.AuthBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid authBy.");
            RuleFor(r => r.UpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy.");
            RuleFor(r => r.IDNo).NotNull();
            RuleFor(r => r.Recordstatus).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }
        private bool CheckRowIDValidForUpdate(SetEAgentMDRt r) {
            return r.Recordstatus == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}