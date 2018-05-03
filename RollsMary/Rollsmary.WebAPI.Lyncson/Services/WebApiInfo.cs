using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;


namespace Rollsmary.WebAPI.Lyncson.Services {
    public class WebApiInfo {
       
      
        public void SetDocument(byte[] filebinay) {
            
            RollsMary.Base.BaseService.SetDocumentRt pRt = new RollsMary.Base.BaseService.SetDocumentRt();
            RollsMary.Base.BaseService.GetDocumentResult pDocumentResult = new RollsMary.Base.BaseService.GetDocumentResult();
            
            pRt.pDocumentModel = new RollsMary.Base.BaseService.GetDocumentResult[1];
            pRt.pDocumentModel[0] = pDocumentResult;
            //System.Runtime.Serialization.ExtensionDataObject dataObject = new System.Runtime.Serialization.ExtensionDataObject();


             RollsMary.Base.Service.BaseRepository baseRepository = new RollsMary.Base.Service.BaseRepository();
            pRt.pByteFile = filebinay;

            RollsMary.Base.BaseService.SetDocumentRp pRp =  baseRepository.SetDocument(pRt);
            
        }
    }
}