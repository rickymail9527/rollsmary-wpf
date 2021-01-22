﻿using RollsMary.Share.Models;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {

    [DataContract]
    public class SetDocumentRt : BaseRt {

        [DataMember]
        public List<GetDocumentResult> pDocumentModel { get; set; }

        [DataMember]
        public byte[] pByteFile { get; set; }
    }
}