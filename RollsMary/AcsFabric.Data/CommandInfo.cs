namespace AcsFabric.Data {

    public class CommandInfo {

        public CommandInfo() {
        }

        public CommandInfo(string pDMCommand, string pQueryCommand, string pCommandParameter) {
            this.DMCommand = pDMCommand;
            this.QueryCommand = pQueryCommand;
            this.CommandParameter = pCommandParameter;
            this.KeyColumn = "";
        }

        public string QueryCommand { get; set; }

        public string DMCommand { get; set; }

        public string CommandParameter { get; set; }

        public string KeyColumn { get; set; }
    }
}