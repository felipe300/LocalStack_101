exports.handler = async (event, context) => {
  // 1. Structured Logging
  // Including request ID helps trace logs in CloudWatch/LocalStack
  console.log(`Request ID: ${context.awsRequestId}`);
  console.log("Received Event:", JSON.stringify(event, null, 2));

  try {
    // 2. Input Validation (Example)
    if (!event) {
      throw new Error("Missing event payload");
    }

    // 3. Logic Execution
    const responseMessage = "Hello from Lambda in LocalStack";

    return {
      statusCode: 200,
      headers: {
        "Content-Type": "application/json",
        "X-Custom-Header": "Lambda-Function-Success",
      },
      body: JSON.stringify({
        message: responseMessage,
        timestamp: new Date().toISOString(),
        requestId: context.awsRequestId,
      }),
    };
  } catch (error) {
    // 4. Centralized Error Handling
    console.error("Error encountered:", error.message);

    return {
      statusCode: 500,
      body: JSON.stringify({
        error: "Internal Server Error",
        details: error.message,
      }),
    };
  }
};
