using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetSMSTableRollRt : SMS.BaseSMSRt {

        [DataMember]
        public List<GetIOU_PLACEResult> pIOUList { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pRollTranRID { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }

        [DataMember]
        public int pIOUCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pRefNoBPlay { get; set; }

        [DataMember]
        public string pUpBody { get; set; }

        [DataMember]
        public string pCageName { get; set; }

        [DataMember]
        public string pExcludeAgent { get; set; }
    }
}