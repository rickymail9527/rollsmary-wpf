using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Global;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System.Data.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public class DocumentRepository : BaseRepository, IDocumentRepository
    {
        private IAutoMapper _autoMapper;
        public DocumentRepository(IAutoMapper pAutoMapper)
        {
            _autoMapper = pAutoMapper;
        }
        public Tuple<int, List<GetDocumentByCategoryTypeRp>> GetDocumentByCategoryAndTypes(long? pRefRID, string pCategory, string pTypeList, int pPage, int pPageSize)
        {
            Func<SUNCRMDataContext, Tuple<int, List<GetDocumentByCategoryTypeRp>>> logic =
                dc =>
                {
                    var recordCount = dc.GetDocumentTotalByCategoryAndTypes(pRefRID, pCategory, pTypeList).Select(r => r.Total ?? 0).FirstOrDefault();
                    var result = _autoMapper.Mapper.Map<IEnumerable<GetDocumentByCategoryAndTypesResult>, IEnumerable<GetDocumentByCategoryTypeRp>>(dc.GetDocumentByCategoryAndTypes(pRefRID, pCategory, pTypeList, pPageSize, pPage)).ToList();
                    return new Tuple<int, List<GetDocumentByCategoryTypeRp>>(recordCount, result);
                };
            return RetrieveDataFromRollsMaryDoc(logic);
        }

        public GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pRefRID)
        {
            Func<SUNCRMDataContext, GetDocumentByRowIDRp> logic =
                dc => dc.GetDocumentByRowID(pRefRID.ToString(), pRowID, 1, 1).Select(r => new GetDocumentByRowIDRp() { wDocName = $"{r.wDocName}.{r.wDocExt}", wFileData = r.wFileData }).FirstOrDefault();
            return RetrieveDataFromRollsMaryDoc(logic);
        }
    }
}