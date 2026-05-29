import asyncio
import random

from bless import (
    BlessServer,
)

SERVICE_UUID = "12345678-1234-5678-1234-56789abcdef0"
CHAR_UUID = "12345678-1234-5678-1234-56789abcdef1"


async def run():
    server = BlessServer(name="BLE_TEST_DEVICE")

    await server.add_new_service(SERVICE_UUID)

    await server.add_new_characteristic(
        SERVICE_UUID,
        CHAR_UUID,
        value=bytearray("Hello", "utf-8"),
        properties=["notify"],
        permissions=["readable"],
    )

    await server.start()

    print("BLE Peripheral Running...")

    while True:
        value = f"Temp: {random.randint(20,35)}"

        server.update_value(
            SERVICE_UUID,
            CHAR_UUID,
            bytearray(value, "utf-8"),
        )

        print(value)

        await asyncio.sleep(1)


asyncio.run(run())