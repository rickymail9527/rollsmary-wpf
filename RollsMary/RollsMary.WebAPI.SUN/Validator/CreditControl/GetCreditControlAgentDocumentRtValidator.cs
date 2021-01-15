using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.CreditControl {
    public class GetCreditControlAgentDocumentRtValidator : AbstractValidator<GetCreditControlAgentDocumentRt> {
        public GetCreditControlAgentDocumentRtValidator() {
            RuleFor(r => r.AgentCodeIn).NotEmpty();
            RuleFor(r => r.Status).Must(CheckStatus).WithMessage("Please input a valid status[A:ACTIVE, D:DELETED, T:TERM].");
            RuleFor(r => r.SizeType).Must(CheckSizeType).WithMessage("Please input a valid sizeType[M:MEDIUM, O:ORIGIN, S:SMALL].");
            RuleFor(r => r.Page).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page.");
            RuleFor(r => r.PageSize).NotEmpty().GreaterThan(0).WithMessage("Please input a valid page size.");
        }

        private bool CheckStatus(char? pStatus) {
            if (pStatus == null)
                return true;
            return RM_Document.STATUS_LIST.Any(s => (char)s == pStatus);
        }

        private bool CheckSizeType(char pSizeType) {
            return RM_Document.SIZE_TYPE_LIST.Any(s => (char)s == pSizeType);
        }
    }
}
