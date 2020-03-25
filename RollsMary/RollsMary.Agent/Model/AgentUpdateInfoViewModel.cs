namespace RollsMary.Agent.Model {
    public class AgentUpdateInfoViewModel {
        public string Type { get; set; }
        public string ObjectName { get; set; }
        public string Action { get; set; }
        public string OldVaue { get; set; }
        public string NewValue { get; set; }
        public long? OrderNum { get; set; }
    }
}
