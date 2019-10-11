using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    public class GetDocumentFileData
    {
        public string wDocName { get; set; }
        public Binary wFileData { get; set; }
    }
}