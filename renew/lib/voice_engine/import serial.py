import serial
import serial.tools.list_ports

def list_available_ports():
    ports = list(serial.tools.list_ports.comports())
    if not ports:
        print("❌ No serial ports found")
        return []

    print("✅ Available Serial Ports:")
    for i, port in enumerate(ports):
        print(f"{i}: {port.device} - {port.description}")
    return ports

def open_serial_port(port_name, baudrate=9600):
    try:
        ser = serial.Serial(
            port=port_name,
            baudrate=baudrate,
            timeout=1
        )
        print(f"🔗 Connected to {port_name}")
        return ser
    except Exception as e:
        print(f"❌ Error opening port: {e}")
        return None

def read_hex_data(ser):
    print("📡 Reading HEX data (Press Ctrl+C to stop)...")
    try:
        while True:
            if ser.in_waiting:
                data = ser.read(ser.in_waiting)
                hex_data = data.hex().upper()
                print(f"HEX → {hex_data}")
    except KeyboardInterrupt:
        print("\n🛑 Stopped by user")
        ser.close()

# -------- MAIN --------
ports = list_available_ports()

if ports:
    choice = input("\nEnter port index OR port number (e.g., 8 for COM8): ")

    if choice.isdigit():
        if int(choice) < len(ports):
            port_name = ports[int(choice)].device
        else:
            port_name = f"COM{choice}"
    else:
        port_name = choice

    ser = open_serial_port(port_name, baudrate=9600)

    if ser:
        read_hex_data(ser)