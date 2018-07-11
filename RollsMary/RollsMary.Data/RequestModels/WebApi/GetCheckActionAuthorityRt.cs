using RollsMary.Share.Models;
using System;
using System.ComponentModel;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCheckActionAuthorityRt : BaseRt {
        [DataMember]
        public string pFunctionCd { get; set; }

        [DataMember]
        public string pActionCode { get; set; }

        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        [DefaultValue(0)]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }


    }
}
