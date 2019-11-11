using System;

namespace AcsFabric.Attributes {

    public class Notes : Attribute {
        protected String description;

        public Notes(String pDesc) {
            this.description = pDesc;
        }

        public String Description {
            get {
                return this.description;
            }
        }
    }
}