using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class GetAgentAchievementSummaryDBResult
    {
        private DateTime _createdDate;
        public DateTime CreatedDate { get { return _createdDate; } }

        private Dictionary<string, decimal?> _latestMonthsTotal;
        public Dictionary<string, decimal?> LatestMonthsTotal { get { return _latestMonthsTotal; } }

        public GetAgentAchievementSummaryDBResult(DateTime pCreatedDate, Dictionary<string, decimal?> pLatestMonthsTotal)
        {
            _createdDate = pCreatedDate;
            _latestMonthsTotal = pLatestMonthsTotal;
        }
    }
}