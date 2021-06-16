namespace RollsMary.Rolling.RollingService {
    public partial class GetProgramCentreAgentResult {
        public string ProgramNameDisplayTitle {
            get {
                return string.Format("{0} - {1}", RefNo ?? string.Empty, ProgramName ?? string.Empty);
            }
        }
    }
}
