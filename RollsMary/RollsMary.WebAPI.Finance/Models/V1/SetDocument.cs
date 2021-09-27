using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using RollsMary.WebAPI.Finance.DataContext;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetDocumentRt {
    
        [JsonProperty(PropertyName = "documentModel")]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [JsonProperty(PropertyName = "byteFile")]
        public byte[] pByteFile { get; set; }

        [JsonProperty(PropertyName = "actionType")]
        public char? bActionType { get; set; }

        [JsonProperty(PropertyName = "mainCompNo")]
        public int? bMainCompNo { get; set; }

    }

  
}