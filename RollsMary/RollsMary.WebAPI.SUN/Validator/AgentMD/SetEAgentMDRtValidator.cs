using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.Validator.CreditApplication
{
    public class SetEAgentMDRtValidator : AbstractValidator<SetEAgentMDRt>
    {
        public SetEAgentMDRtValidator()
        {
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r.wAgentCodeIn).NotEmpty();
            RuleFor(r => r.wAuthBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid authBy.");
            RuleFor(r => r.wUpdBy).NotEmpty().GreaterThan(0).WithMessage("Please input a valid updBy.");
            RuleFor(r => r.wIDNo).NotNull();
            RuleFor(r => r.wRecordstatus).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }
        private bool CheckRowIDValidForUpdate(SetEAgentMDRt r)
        {
            return r.wRecordstatus == Share.Global.Constants.RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus)
        {
            return pRecordStatus != RecordStatus.UNKNOWN;
        }
    }
}