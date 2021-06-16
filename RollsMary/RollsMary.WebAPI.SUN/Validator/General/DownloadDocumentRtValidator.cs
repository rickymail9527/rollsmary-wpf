using FluentValidation;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.Validator.General
{
    public class DownloadDocumentRtValidator : AbstractValidator<DownloadDocumentRt>
    {
        public DownloadDocumentRtValidator()
        {
            RuleFor(r => r.RefRID).NotEmpty();
            RuleFor(r => r.RowID).NotEmpty();
        }
    }
}