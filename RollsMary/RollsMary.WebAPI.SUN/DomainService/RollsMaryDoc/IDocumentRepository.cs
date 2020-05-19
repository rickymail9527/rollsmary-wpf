using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc {
    public interface IDocumentRepository {
        Tuple<int, List<GetDocumentByCategoryTypeRp>> GetDocumentByCategoryAndTypes(long? pRefRID, string pCategory, string[] pTypeList, DocumentStatus[] pStatusList, int pPage, int pPageSize);
        GetDocumentFileData GetDocumentFileDataBy(long pRowID, long pRefRID);
    }
}