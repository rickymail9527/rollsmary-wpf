using System;

namespace RollsMary.Data.RequestModels.Redis {
    [Serializable]
    public class RedisAgentLastTran {
        public string wAgentCodeIn { get; set; }

        public string wTransactionType { get; set; }

        public DateTime wUpdDt { get; set; }
    }
}
