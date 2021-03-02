namespace RollsMary.UnitTest.Models {

    public class Constant {
        public const string NODE_STYLE_SUCCESS = "fill:#f9f,stroke:#333,stroke-width:4px;";
        public const string NODE_STYLE_FAILED = "fill:#ccf,stroke:#f66,stroke-width:2px,stroke-dasharray: 5, 5;";
        public const string NODE_ERROR_MSG = "fill:#f44,stroke:#666,stroke-width:2px,stroke-dasharray: 5, 5;";
    }

    public enum FLOW_STEP_TYPE {
        BEGIN = 0,
        TASK,
        DECISION,
        END
    };

    public class StepModel {
        public string NodeName { get; set; }
        public FLOW_STEP_TYPE Type { get; set; }
        public string ParentNodeName { get; set; }
        public FLOW_STEP_TYPE ParentType { get; set; }
        public string ResultCode { get; set; }
        public string ResultMsg { get; set; }
    }
}