using RollsMary.Data.DataContext.OperateDbContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class SetCustomerRt : BaseListRt {

        [DataMember]
        public List<GetCustomerResult> pLst { get; set; }

        [DataMember]
        public List<GetCustomerFilterResult> pFilterLst { get; set; }


        [DataMember]
        public string pAgentCodeIn { get; set; }


        [DataMember]
        public string pCName { get; set; }


        [DataMember]
        public string pGroup { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }


        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public DateTime pUpdDt { get; set; }
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pNickName { get; set; }

    }
}