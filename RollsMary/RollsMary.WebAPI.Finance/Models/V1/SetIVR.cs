namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class SetIVRModel {
        public string LicenseKey { get; set; }

        public long RequestId { get; set; }

        public string AgentCodeIn { get; set; }

        public string IVR_Old { get; set; }

        public string IVR_New { get; set; }

        public string IVR_Confirm { get; set; }
    }
}