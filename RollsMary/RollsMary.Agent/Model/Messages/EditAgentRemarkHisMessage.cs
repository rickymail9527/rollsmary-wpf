using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Agent.Model {
    public class EditAgentRemarkHisMessage : ModelBase {

      public long RowId { get; set; }

      public char pActionType { get; set; }

      public string AgentCodeIn { get; set; }
    }
}
