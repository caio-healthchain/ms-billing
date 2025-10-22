import { Request, Response } from 'express';
import { BaseController } from './base.controller';
import { ApiResponse, PaginatedResponse } from '@/types';

/**
 * @swagger
 * components:
 *   schemas:
 *     Billing:
 *       type: object
 *       properties:
 *         id:
 *           type: string
 *           description: ID único do billing
 *         name:
 *           type: string
 *           description: Nome do billing
 *         status:
 *           type: string
 *           enum: [active, inactive, pending]
 *           description: Status do billing
 *         createdAt:
 *           type: string
 *           format: date-time
 *           description: Data de criação
 *         updatedAt:
 *           type: string
 *           format: date-time
 *           description: Data de atualização
 *       required:
 *         - id
 *         - name
 *         - status
 *     CreateBillingRequest:
 *       type: object
 *       properties:
 *         name:
 *           type: string
 *           description: Nome do billing
 *         status:
 *           type: string
 *           enum: [active, inactive, pending]
 *           description: Status inicial
 *       required:
 *         - name
 *     UpdateBillingRequest:
 *       type: object
 *       properties:
 *         name:
 *           type: string
 *           description: Nome do billing
 *         status:
 *           type: string
 *           enum: [active, inactive, pending]
 *           description: Status do billing
 */

export class BillingController extends BaseController {
  
  /**
   * @swagger
   * /api/v1/billings:
   *   get:
   *     summary: Listar billings
   *     description: Retorna uma lista paginada de billings
   *     tags:
   *       - Billings
   *     parameters:
   *       - in: query
   *         name: page
   *         schema:
   *           type: integer
   *           minimum: 1
   *           default: 1
   *         description: Número da página
   *       - in: query
   *         name: limit
   *         schema:
   *           type: integer
   *           minimum: 1
   *           maximum: 100
   *           default: 20
   *         description: Itens por página
   *       - in: query
   *         name: search
   *         schema:
   *           type: string
   *         description: Termo de busca
   *       - in: query
   *         name: status
   *         schema:
   *           type: string
   *           enum: [active, inactive, pending]
   *         description: Filtrar por status
   *     responses:
   *       200:
   *         description: Lista de billings recuperada com sucesso
   *         content:
   *           application/json:
   *             schema:
   *               allOf:
   *                 - $ref: '#/components/schemas/ApiResponse'
   *                 - type: object
   *                   properties:
   *                     data:
   *                       $ref: '#/components/schemas/PaginatedResponse'
   *       400:
   *         $ref: '#/components/responses/BadRequest'
   *       401:
   *         $ref: '#/components/responses/Unauthorized'
   *       500:
   *         $ref: '#/components/responses/InternalServerError'
   */
  async list(req: Request, res: Response): Promise<void> {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 20;
      const search = req.query.search as string;
      const status = req.query.status as string;

      // Simular dados para demonstração
      const mockData = Array.from({ length: limit }, (_, i) => ({
        id: `billing-${(page - 1) * limit + i + 1}`,
        name: `Billing ${(page - 1) * limit + i + 1}`,
        status: ['active', 'inactive', 'pending'][i % 3],
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      }));

      const response: ApiResponse<PaginatedResponse<any>> = {
        success: true,
        message: 'Billings retrieved successfully',
        data: {
          items: mockData,
          pagination: {
            page,
            limit,
            total: 100,
            totalPages: Math.ceil(100 / limit),
            hasNext: page < Math.ceil(100 / limit),
            hasPrev: page > 1,
          },
        },
        timestamp: new Date().toISOString(),
      };

      res.json(response);
    } catch (error) {
      this.sendError(res, 'Failed to retrieve billings', 500);
    }
  }

  /**
   * @swagger
   * /api/v1/billings/{id}:
   *   get:
   *     summary: Obter billing por ID
   *     description: Retorna um billing específico pelo ID
   *     tags:
   *       - Billings
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID do billing
   *     responses:
   *       200:
   *         description: Billing recuperado com sucesso
   *         content:
   *           application/json:
   *             schema:
   *               allOf:
   *                 - $ref: '#/components/schemas/ApiResponse'
   *                 - type: object
   *                   properties:
   *                     data:
   *                       $ref: '#/components/schemas/Billing'
   *       404:
   *         $ref: '#/components/responses/NotFound'
   *       500:
   *         $ref: '#/components/responses/InternalServerError'
   */
  async getById(req: Request, res: Response): Promise<void> {
    try {
      const { id } = req.params;

      // Simular busca por ID
      const mockData = {
        id,
        name: `Billing ${id}`,
        status: 'active',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      };

      this.sendResponse(res, mockData, 'Billing retrieved successfully');
    } catch (error) {
      this.sendError(res, 'Billing not found', 404);
    }
  }

  /**
   * @swagger
   * /api/v1/billings:
   *   post:
   *     summary: Criar novo billing
   *     description: Cria um novo billing
   *     tags:
   *       - Billings
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             $ref: '#/components/schemas/CreateBillingRequest'
   *     responses:
   *       201:
   *         description: Billing criado com sucesso
   *         content:
   *           application/json:
   *             schema:
   *               allOf:
   *                 - $ref: '#/components/schemas/ApiResponse'
   *                 - type: object
   *                   properties:
   *                     data:
   *                       $ref: '#/components/schemas/Billing'
   *       400:
   *         $ref: '#/components/responses/BadRequest'
   *       401:
   *         $ref: '#/components/responses/Unauthorized'
   *       500:
   *         $ref: '#/components/responses/InternalServerError'
   */
  async create(req: Request, res: Response): Promise<void> {
    try {
      const { name, status } = req.body;

      // Simular criação
      const mockData = {
        id: `billing-${Date.now()}`,
        name,
        status: status || 'pending',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
      };

      res.status(201);
      this.sendResponse(res, mockData, 'Billing created successfully');
    } catch (error) {
      this.sendError(res, 'Failed to create billing', 500);
    }
  }

  /**
   * @swagger
   * /api/v1/billings/{id}:
   *   put:
   *     summary: Atualizar billing
   *     description: Atualiza um billing existente
   *     tags:
   *       - Billings
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID do billing
   *     requestBody:
   *       required: true
   *       content:
   *         application/json:
   *           schema:
   *             $ref: '#/components/schemas/UpdateBillingRequest'
   *     responses:
   *       200:
   *         description: Billing atualizado com sucesso
   *         content:
   *           application/json:
   *             schema:
   *               allOf:
   *                 - $ref: '#/components/schemas/ApiResponse'
   *                 - type: object
   *                   properties:
   *                     data:
   *                       $ref: '#/components/schemas/Billing'
   *       404:
   *         $ref: '#/components/responses/NotFound'
   *       400:
   *         $ref: '#/components/responses/BadRequest'
   *       500:
   *         $ref: '#/components/responses/InternalServerError'
   */
  async update(req: Request, res: Response): Promise<void> {
    try {
      const { id } = req.params;
      const { name, status } = req.body;

      // Simular atualização
      const mockData = {
        id,
        name: name || `Billing ${id}`,
        status: status || 'active',
        createdAt: new Date(Date.now() - 86400000).toISOString(), // 1 day ago
        updatedAt: new Date().toISOString(),
      };

      this.sendResponse(res, mockData, 'Billing updated successfully');
    } catch (error) {
      this.sendError(res, 'Failed to update billing', 500);
    }
  }

  /**
   * @swagger
   * /api/v1/billings/{id}:
   *   delete:
   *     summary: Excluir billing
   *     description: Exclui um billing existente
   *     tags:
   *       - Billings
   *     parameters:
   *       - in: path
   *         name: id
   *         required: true
   *         schema:
   *           type: string
   *         description: ID do billing
   *     responses:
   *       200:
   *         description: Billing excluído com sucesso
   *         content:
   *           application/json:
   *             schema:
   *               $ref: '#/components/schemas/ApiResponse'
   *       404:
   *         $ref: '#/components/responses/NotFound'
   *       500:
   *         $ref: '#/components/responses/InternalServerError'
   */
  async delete(req: Request, res: Response): Promise<void> {
    try {
      const { id } = req.params;

      // Simular exclusão
      this.sendResponse(res, null, 'Billing deleted successfully');
    } catch (error) {
      this.sendError(res, 'Failed to delete billing', 500);
    }
  }
}
