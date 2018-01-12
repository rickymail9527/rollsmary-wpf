using RollsMary.Data.DataContext.OthersContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetProcessSMSToQueProcsV2Rt : BaseRt {
        [DataMember]
        public List<GetIOUWarnSMSResult> pDataIOUWarn { get; set; }

        [DataMember]
        public List<Share.Models.SMS.eSMSExten> pDataSMS { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pMType { get; set; }

        [DataMember]
        public char? pActionType { get; set; }

        [DataMember]
        public int? pMainCompNo { get; set; }

        [DataMember]
        public string pNonceToken { get; set; }
    }
}
