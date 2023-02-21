using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class SetRemittanceExchangeRt : BaseRt {

        [DataMember]
        public List<Share.Models.SUNERP_EX.GetRemittanceTranExchangeModel> pData;

        [DataMember]
        public int pCompNo;

        [DataMember]
        public char pTryRun;

        [DataMember]
        public char pIsCancel;

        [DataMember]
        public char pIsReserved;

        [DataMember]
        public long pUpdBy;

        [DataMember]
        public long pAuthBy;

    }
}