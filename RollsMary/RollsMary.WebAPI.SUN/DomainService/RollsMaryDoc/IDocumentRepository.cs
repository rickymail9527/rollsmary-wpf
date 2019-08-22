using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public interface IDocumentRepository
    {
        Tuple<int, List<GetDocumentByCategoryTypeRp>> GetDocumentByCategoryAndTypes(long? pRefRID, string pCategory, string pType, int pPage, int pPageSize);
        GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pRefRID);
    }
}