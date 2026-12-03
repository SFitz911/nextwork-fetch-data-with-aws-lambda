import assert from "node:assert/strict";
import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, PutCommand } from "@aws-sdk/lib-dynamodb";
import { handler } from "./index.mjs";

const ddb = DynamoDBDocumentClient.from(new DynamoDBClient({}));
await ddb.send(new PutCommand({ TableName: "UserData", Item: { userId: "1", name: "Test User", email: "test@example.com" } }));
const item = await handler({ userId: "1" });
assert.deepEqual(item, { userId: "1", name: "Test User", email: "test@example.com" });
console.log("PASS: test event {userId: '1'} returned", JSON.stringify(item));
assert.equal(await handler({ userId: 2 }), null);
console.log("PASS: missing user returns null");
