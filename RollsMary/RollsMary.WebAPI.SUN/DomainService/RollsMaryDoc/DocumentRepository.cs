using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc {
    public class DocumentRepository : BaseRepository, IDocumentRepository {
        private IAutoMapper _autoMapper;
        public DocumentRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }
        public Tuple<int, List<GetDocumentByCategoryTypeRp>> GetDocumentByCategoryAndTypes(long? pRefRID, string pCategory, string pTypeList, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetDocumentByCategoryTypeRp>>> logic =
                dc => {
                    var recordCount = dc.GetDocumentTotalByCategoryAndTypes(pRefRID, pCategory, pTypeList, "A", "O").Select(r => r.Total ?? 0).FirstOrDefault();
                    var result = _autoMapper.Mapper.Map<IEnumerable<GetDocumentByCategoryAndTypesResult>, IEnumerable<GetDocumentByCategoryTypeRp>>(dc.GetDocumentByCategoryAndTypes(pRefRID, pCategory, pTypeList, pPageSize, pPage)).ToList();
                    return new Tuple<int, List<GetDocumentByCategoryTypeRp>>(recordCount, result);
                };
            return RetrieveDataFromRollsMaryDoc(logic);
        }

        public GetDocumentFileData GetDocumentFileDataBy(long pRowID, long pRefRID) {
            Func<SUN_SUNERPDataContext, GetDocumentFileData> logic =
                dc => dc.GetDocumentByRowID(pRefRID.ToString(), pRowID, 1, 1).Select(r => new GetDocumentFileData() { wDocName = $"{r.wDocName}.{r.wDocExt}", wFileData = r.wFileData }).FirstOrDefault();
            return RetrieveDataFromRollsMaryDoc(logic);
        }
    }
}