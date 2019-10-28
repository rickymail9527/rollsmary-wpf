using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.AutoMapper;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public class DocumentService : IDocumentService
    {
        private readonly DocumentRepository _ownDocRepository;
        private readonly IAutoMapper _autoMapper;
        public DocumentService(DocumentRepository pOwnDocRepository, IAutoMapper pAutoMapper)
        {
            _ownDocRepository = pOwnDocRepository;
            _autoMapper = pAutoMapper;
        }
        public GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pRefRID)
        {
            var result = _autoMapper.Mapper.Map<GetDocumentFileData, GetDocumentByRowIDRp>(_ownDocRepository.GetDocumentFileDataBy(pRowID, pRefRID));
            GetDocumentByRowIDRp rp = new GetDocumentByRowIDRp();
            rp.wSuccess = true;
            if (result != null) {
                rp.wDocName = result.wDocName;
                rp.wFileData = result.wFileData;
            }
            return rp;
        }
    }
}