using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerTranAgentLstResult {

        private bool __ShowMarketLevelType = false;
        private int __DaysCreated = 999;
        private bool __ShowHighly_Valued = false;

        [DataMember]
        public int DaysCreated {
            get {
                if (CreateDate == null)
                    return 999;
                return DateTime.UtcNow.AddHours(8).Subtract(CreateDate.Value).Days;
            }
            set { __DaysCreated = value; }
        }

        [DataMember]
        public bool ShowMarketLevelType {
            get {

                if ((MarketLevelType ?? "EMPTY") != "EMPTY")
                    __ShowMarketLevelType = true;
                return __ShowMarketLevelType;
            }
            set { __ShowMarketLevelType = value; }
        }

        [DataMember]
        public bool ShowHighly_Valued {
            get {

                if (IsHighly_Valued == "Y")
                    __ShowHighly_Valued = true;
                else
                    __ShowHighly_Valued = false;

                return __ShowHighly_Valued;
            }
            set { __ShowHighly_Valued = value; }
        }
    }
}
