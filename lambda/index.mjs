// Data-tier Lambda from "Fetch Data with AWS Lambda": invoked directly with {"userId": "1"}.
import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, GetCommand } from "@aws-sdk/lib-dynamodb";

const ddb = DynamoDBDocumentClient.from(new DynamoDBClient({ region: process.env.AWS_REGION || "us-east-1" }));

export async function handler(event) {
  const userId = String(event.userId);
  try {
    const data = await ddb.send(new GetCommand({ TableName: "UserData", Key: { userId } }));
    console.log("DynamoDB Response:", JSON.stringify(data));
    if (data.Item) {
      console.log("User data retrieved:", data.Item);
      return data.Item;
    }
    console.log("No user data found.");
    return null;
  } catch (err) {
    console.error("Unable to retrieve data:", err);
    throw new Error("Unable to retrieve data");
  }
}
