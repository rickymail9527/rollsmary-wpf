//Local
// export const apisc_root = "http://localhost/RollsMary.WebAPI.SC";
// export const apitg_root = "http://localhost/RollsMary.WebAPI.TG";

//UAT
export const apisc_root = "http://10.201.80.11:8902";
export const apitg_root = "http://10.201.80.11:8908";

//Live
// export const apisc_root = "http://localhost/RollsMary.WebAPI.SC";
// export const apitg_root = "http://localhost/RollsMary.WebAPI.TG";
  

export function getLicenseKey(sys_source) {
  let wLicenseKey;
  switch (sys_source) {
    case "TG":
      wLicenseKey = "9cca66dc-7539-40b0-b2e2-e980c5402a5e";
      break;

    case "SUN":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "SUNTRIP":
      wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
      break;

    case "BTM":
      wLicenseKey = "42e1b32782cf58bc453499d5177c6c7d";
      break;

    default:
      wLicenseKey = "";
  }
  return wLicenseKey;
}

export function getPublicKey(sys_source) {
  let wPublicKey;
  switch (sys_source) {

    case "SUN":
      wPublicKey = "-----BEGIN PUBLIC KEY-----"
      +"MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQChoE6Jb8I5r26H+NOLostSPL7T"
      +"brBvAJK+ESe5/1OXC6iYRw08mu7EPjINLB+7cTfKRLQ/zut6GG4OtqQOnc+fHq0X"
      +"gV9VEBaYhWLAkS3x2Dd7vuZsi8FJcnzQmKssvAJwryCFr7arYd//wYrxf5qAFNHn"
      +"GUBQ/kNZAnCMH9ykqQIDAQAB"
      +"-----END PUBLIC KEY-----";
      break;
    
    case "TG":
    case "SUNTRIP":
      wPublicKey = "-----BEGIN PUBLIC KEY-----"
      +"MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCroL6e0rWJdFZua4CfyYlb9fCi"
      +"Z1NvUM5GA0VAEps3iCiz0NcKaogwAOdoUjD4QggwMp/iwJ446BQ2vHvPtcnLzvDw"
      +"Wgp3yq0n/ok+V16oIIT1UK+h1t2kR1ZuuPIXmjuYSi+pvkgSJTC2VnHAkNXfMEY4"
      +"ifGmcQdgp5OIxmGmRwIDAQAB"
      +"-----END PUBLIC KEY-----";
      break;

    case "BTM":
      wPublicKey = "-----BEGIN PUBLIC KEY-----"
      +"MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDTCgO10eQS1ANAki5Av6TILOTJ"
      +"cHfZxzDjE77+dP5/DzSxUnOBRbP5SGVtjkUPHsnxrvZ6UOvVf3ZavjeAfkuztomB"
      +"9RZF0ZLX3f9/pumtvzQQ8bgDMi5Td+QFJ2egru8KEkKi4vlrAP0gn2fODMldx6mF"
      +"L9wCaTnAEnmfcYITfQIDAQAB"
      +"-----END PUBLIC KEY-----";
      break;

    default:
      wPublicKey = "";
  }
  return wPublicKey;
}




