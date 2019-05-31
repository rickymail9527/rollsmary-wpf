using System.Collections.Generic;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Models;

namespace RollsMary.Agent.Model {
    public class NewAgentCodeRowModel {
        public List<Option> ColumnsList { get; set; }

        public NewAgentCodeRowModel(List<GetNewAgentCodeListResult> pList) {
            ColumnsList = new List<Option>();
            foreach (var item in pList) {
                ColumnsList.Add(new Option() { Title = item.wAgentCode });
            }
        }
    }
}
