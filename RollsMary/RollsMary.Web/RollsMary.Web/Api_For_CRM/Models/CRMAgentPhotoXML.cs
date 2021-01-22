using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Web.Api_For_CRM.Models {
    public class CRMAgentPhotoXML : IDisposable {
        public CRMAgentPhotoXML() {
        }
        public string recordKey { get; set; }
        public string imageNumber { get; set; }
        public string imageBinary { get; set; }



        public void Dispose() {

        }
    }
}