using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SetProcessMonthlyInterestRt : BaseRt {

        [DataMember]
        public List<GetMonthlyInterestResult> pData { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pInputDate { get; set; }

        [DataMember]
        public string pInputShift { get; set; }

        [DataMember]
        public string pPeriodCodeIn { get; set; }

        [DataMember]
        public string pCounter { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public bool pIsMonthlySendInterest { get; set; }
    }
}