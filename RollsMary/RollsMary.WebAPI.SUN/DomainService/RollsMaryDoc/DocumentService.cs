using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public class DocumentService : IDocumentService
    {
        private readonly DocumentRepository _ownDocRepository;
        public DocumentService(DocumentRepository pOwnDocRepository)
        {
            _ownDocRepository = pOwnDocRepository;
        }
        public GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pRefRID)
        {
            return _ownDocRepository.GetDocumentFileDataBy(pRowID, pRefRID);
        }
    }
}