using RollsMary.WebAPI.SUN.Models.ApiGeneral;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public interface IDocumentService
    {
        GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pAgentRowID);
    }
}