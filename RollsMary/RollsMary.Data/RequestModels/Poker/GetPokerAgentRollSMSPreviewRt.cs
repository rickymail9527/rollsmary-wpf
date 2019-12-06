
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPokerAgentRollSMSPreviewRt {


        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pUUID { get; set; }

        [DataMember]
        public long pPokerCentreRID { get; set; }

        [DataMember]
        public string pCageCName { get; set; }

        [DataMember]
        public string pCageEName { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

    }
}
