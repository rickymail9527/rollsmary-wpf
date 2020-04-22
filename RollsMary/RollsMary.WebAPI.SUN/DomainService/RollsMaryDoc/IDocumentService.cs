using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc {
    public interface IDocumentService {
        GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pAgentRowID);
        Task<List<long>> ManageDocuments(long pRefRID, string pRefTable, string pCategory, List<FileInfoRt> pFileInfoList, long pUpdBy);
    }
}