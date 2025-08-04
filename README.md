# ☕ AI 点咖啡助理系统 (Agent + MCP 工具服务)

> **实习项目** - 完整的 AI 咖啡订购系统，包含飞书机器人和 MCP 工具服务

## 🎯 项目概述

开发一个完整的 AI 助理系统，用户通过飞书聊天发起"点咖啡"请求，由机器人（Agent）驱动 LLM 理解意图，并通过 tool use 结构调用一个本地的 MCP 工具服务实现"获取菜单 / 创建订单"等功能。

## 📁 项目结构

```
/ai-coffee-assistant/
├── cmd/                      # 主程序入口
│   ├── agent/main.go        # 飞书机器人服务 (端口 8080)
│   └── mcp/main.go          # MCP 工具服务 (端口 8081)
├── agent/                   # 飞书机器人逻辑
│   ├── feishu_webhook.go    # 处理飞书 webhook
│   ├── llm_client.go        # LLM 调用和 tool_call 解析  
│   ├── tool_dispatcher.go   # 工具调度到 MCP 服务
│   └── reply_renderer.go    # 消息回复和进度推送
├── mcp/                     # MCP 工具服务接口
│   ├── menu.go             # GET /coffee_menu
│   ├── create_order.go     # POST /create_order  
│   └── sse.go              # GET /sse/:session_id
├── internal/               # 公共类型定义
│   ├── types.go           # 数据结构定义
│   └── config.go          # 配置管理
├── go.mod
├── Makefile
├── config.example         # 配置模板
└── README.md
```

## ⚡ 快速开始

### 1. 环境配置

```bash
# 复制配置模板
cp config.example .env

# 编辑 .env 文件，填入你的:
# - 飞书应用凭证
# - OpenAI/Claude API 密钥
```

### 2. 运行服务

```bash
# 安装依赖
make deps

# 启动 MCP 工具服务 (端口 8081)
make run-mcp

# 启动飞书机器人服务 (端口 8080) 
make run-agent

# 或同时启动两个服务
make run-all
```

### 3. 测试工具接口

```bash
# 测试获取菜单
curl http://localhost:8081/coffee_menu

# 测试创建订单
curl -X POST http://localhost:8081/create_order \
  -H "Content-Type: application/json" \
  -d '{"drink":"latte","temperature":"hot","sugar":"none","user":"u_123456"}'

# 测试 SSE
curl http://localhost:8081/sse/session_123
```

---

## 🛠️ 实现指南

### 核心组件实现要求

#### 1. **飞书机器人 (Agent)**

**文件**: `agent/feishu_webhook.go`
- [ ] 实现 POST `/webhook` 接收飞书消息
- [ ] 解析 `FeishuMessage` 结构
- [ ] 调用 LLM 处理用户输入
- [ ] 回复消息到飞书

**文件**: `agent/llm_client.go`  
- [ ] 集成 Claude / Gemini / Qwen
- [ ] 定义工具 schema (get_menu, create_order)
- [ ] 解析 LLM 返回的 tool_call
- [ ] 处理函数调用格式

**文件**: `agent/tool_dispatcher.go`
- [ ] 根据 tool_call 路由到对应 MCP 接口
- [ ] 发起 HTTP 请求到 MCP 服务
- [ ] 处理 MCP 服务响应

**文件**: `agent/reply_renderer.go`
- [ ] 格式化 MCP 响应为用户友好消息
- [ ] 支持进度更新推送
- [ ] 支持富文本/卡片消息

#### 2. **MCP 工具服务**

**文件**: `mcp/menu.go`
- [ ] 实现 `GET /coffee_menu` 接口
- [ ] 返回咖啡菜单 JSON 数据
- [ ] 包含价格、描述、可用性

**文件**: `mcp/create_order.go`
- [ ] 实现 `POST /create_order` 接口  
- [ ] 接收订单参数 (drink, temperature, sugar, user)
- [ ] 生成订单 ID 和预计时间
- [ ] 触发 SSE 进度更新

**文件**: `mcp/sse.go`
- [ ] 实现 `GET /sse/:session_id` 接口
- [ ] 使用 `text/event-stream` 格式
- [ ] 发送 `progress` 和 `done` 事件
- [ ] 管理会话连接

#### 3. **公共模块**

**文件**: `internal/config.go`
- [ ] 定义配置结构体
- [ ] 从环境变量加载配置
- [ ] 包含飞书凭证、LLM API 密钥等

**文件**: `internal/types.go` 
- [ ] 已定义基础数据结构
- [ ] 可根据需要扩展

---

## 📋 验收标准

| 功能模块 | 验收要求 |
|---------|----------|
| 飞书集成 | ✅ 能接收和回复飞书消息 |
| LLM 调用 | ✅ 成功生成 tool_call，识别点咖啡意图 |
| 工具调度 | ✅ 正确路由到 MCP 接口 |
| MCP 服务 | ✅ 菜单查询和订单创建功能正常 |
| SSE 推流 | ✅ 实时反馈订单处理进度 |
| 完整流程 | ✅ 用户发消息 → 点咖啡 → 收到确认 |

---

## 🔧 开发提示

### LLM Tool Schema 示例

```json
{
  "name": "get_menu",
  "description": "获取咖啡菜单",
  "parameters": {
    "type": "object", 
    "properties": {}
  }
}

{
  "name": "create_order", 
  "description": "创建咖啡订单",
  "parameters": {
    "type": "object",
    "properties": {
      "drink": {"type": "string", "description": "咖啡类型"},
      "temperature": {"type": "string", "enum": ["hot", "cold"]},
      "sugar": {"type": "string", "enum": ["none", "little", "normal", "extra"]},
      "user": {"type": "string", "description": "用户ID"}
    },
    "required": ["drink", "temperature", "user"]
  }
}
```

### SSE 响应格式

```
event: progress
data: 正在获取菜单...

event: progress  
data: 正在创建订单...

event: done
data: ☕ 订单成功：热拿铁，无糖，15分钟后送达
```

---

## 📚 参考资源

- [飞书开放平台](https://open.feishu.cn/document/)
- [OpenAI Function Calling](https://platform.openai.com/docs/guides/function-calling)
- [Gin Web Framework](https://gin-gonic.com/docs/)
- [Server-Sent Events](https://developer.mozilla.org/en-US/docs/Web/API/Server-sent_events)

---

**🎯 开始实现吧！记住要先实现基础功能，再逐步完善。Good luck! ☕**
