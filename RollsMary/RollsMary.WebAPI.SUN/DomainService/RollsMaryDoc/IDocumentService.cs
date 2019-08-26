using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc
{
    public interface IDocumentService
    {
        GetDocumentByRowIDRp GetDocumentFileDataBy(long pRowID, long pAgentRowID);
    }
}